use crate::auth::{get_valid_access_token, SharedAuthState};
use anyhow::Result;
use chrono::{DateTime, Local, Utc};
use regex::Regex;
use serde::{Deserialize, Serialize};
use std::collections::HashSet;
use std::sync::{Arc, Mutex};

// ─── Public data types ────────────────────────────────────────────────────────

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CalendarMeta {
    pub id: String,
    pub summary: String,
    pub background_color: String,
    pub is_primary: bool,
    pub is_enabled: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub enum MeetingStatus {
    Standby,
    Launching,
    Airborne,
    Departed,
    Missed,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Meeting {
    pub id: String,          // deterministic from google_event_id
    pub google_event_id: String,
    pub title: String,
    pub start_time: DateTime<Utc>,
    pub end_time: DateTime<Utc>,
    pub calendar_name: String,
    pub calendar_color: String,
    pub meeting_link: Option<String>,
    pub attendee_count: usize,
    pub is_recurring: bool,
    pub is_organizer: bool,
    pub html_link: Option<String>,
    pub status: MeetingStatus,
    pub url_opened: bool,
    pub jet_color: String,   // hex color for the jet icon
}

impl Meeting {
    pub fn priority_score(&self) -> i32 {
        let mut score = 0i32;
        if self.meeting_link.is_some() { score += 50; }
        if self.is_organizer { score += 30; }
        score += (self.attendee_count as i32 * 3).min(30);
        let dur = (self.end_time - self.start_time).num_seconds();
        if dur >= 3600 { score += 20; }
        else if dur >= 1800 { score += 10; }
        if self.is_recurring { score += 5; }
        score
    }
}

// ─── Shared calendar state ────────────────────────────────────────────────────

pub struct CalendarState {
    pub calendars: Vec<CalendarMeta>,
    pub meetings: Vec<Meeting>,
    pub last_sync: Option<DateTime<Utc>>,
    pub enabled_calendar_ids: HashSet<String>,
}

impl Default for CalendarState {
    fn default() -> Self {
        Self {
            calendars: Vec::new(),
            meetings: Vec::new(),
            last_sync: None,
            enabled_calendar_ids: HashSet::new(),
        }
    }
}

pub type SharedCalendarState = Arc<Mutex<CalendarState>>;

// ─── Google Calendar API types ────────────────────────────────────────────────

#[derive(Deserialize)]
struct CalendarListResponse {
    items: Option<Vec<CalendarListEntry>>,
}

#[derive(Deserialize)]
struct CalendarListEntry {
    id: String,
    summary: Option<String>,
    #[serde(rename = "backgroundColor")]
    background_color: Option<String>,
    primary: Option<bool>,
    selected: Option<bool>,
}

#[derive(Deserialize)]
struct EventsResponse {
    items: Option<Vec<Event>>,
    #[serde(rename = "nextPageToken")]
    next_page_token: Option<String>,
}

#[derive(Deserialize)]
struct Event {
    id: String,
    summary: Option<String>,
    start: EventTime,
    end: EventTime,
    status: Option<String>,
    attendees: Option<Vec<Attendee>>,
    #[serde(rename = "hangoutLink")]
    hangout_link: Option<String>,
    #[serde(rename = "conferenceData")]
    conference_data: Option<ConferenceData>,
    description: Option<String>,
    location: Option<String>,
    #[serde(rename = "htmlLink")]
    html_link: Option<String>,
    #[serde(rename = "recurringEventId")]
    recurring_event_id: Option<String>,
    organizer: Option<Organizer>,
}

#[derive(Deserialize)]
struct EventTime {
    #[serde(rename = "dateTime")]
    date_time: Option<String>,
}

#[derive(Deserialize)]
struct Attendee {
    #[serde(rename = "self")]
    is_self: Option<bool>,
    #[serde(rename = "responseStatus")]
    response_status: Option<String>,
    #[allow(dead_code)]
    email: Option<String>,
}

#[derive(Deserialize)]
struct ConferenceData {
    #[serde(rename = "entryPoints")]
    entry_points: Option<Vec<EntryPoint>>,
}

#[derive(Deserialize)]
struct EntryPoint {
    #[serde(rename = "entryPointType")]
    entry_point_type: Option<String>,
    uri: Option<String>,
}

#[derive(Deserialize)]
struct Organizer {
    #[serde(rename = "self")]
    is_self: Option<bool>,
}

// ─── Link extraction ──────────────────────────────────────────────────────────

static LINK_PATTERNS: &[&str] = &[
    r"https://meet\.google\.com/[a-z]{3}-[a-z]{4}-[a-z]{3}",
    r"https://meet\.google\.com/[a-zA-Z0-9_\-]+",
    r"https://[\w.-]*zoom\.us/j/\d+[\w?=&\-]*",
    r"https://teams\.microsoft\.com/l/meetup-join/\S+",
    r"https://[\w.-]*webex\.com/\S+",
    r"https://[\w.-]*whereby\.com/\S+",
    r"https://[\w.-]*around\.co/\S+",
];

fn extract_meeting_link(event: &Event) -> Option<String> {
    if let Some(h) = &event.hangout_link {
        return Some(h.clone());
    }
    if let Some(cd) = &event.conference_data {
        if let Some(eps) = &cd.entry_points {
            if let Some(ep) = eps.iter().find(|e| e.entry_point_type.as_deref() == Some("video")) {
                if let Some(uri) = &ep.uri {
                    return Some(uri.clone());
                }
            }
        }
    }
    let search = [event.location.as_deref(), event.description.as_deref()]
        .iter()
        .filter_map(|s| *s)
        .collect::<Vec<_>>()
        .join("\n");
    if search.is_empty() { return None; }

    for pattern in LINK_PATTERNS {
        if let Ok(re) = Regex::new(pattern) {
            if let Some(m) = re.find(&search) {
                let raw = m.as_str().trim_end_matches(&['.', ',', ';', ')', '>', '"', '\''][..]);
                return Some(raw.to_string());
            }
        }
    }
    None
}

// ─── Deterministic ID from Google event ID ────────────────────────────────────

fn deterministic_id(event_id: &str) -> String {
    let mut h = [0u8; 16];
    for (i, byte) in event_id.bytes().enumerate() {
        h[i % 16] ^= byte;
        h[(i + 7) % 16] = h[(i + 7) % 16].wrapping_add(byte);
    }
    h[6] = (h[6] & 0x0f) | 0x40;
    h[8] = (h[8] & 0x3f) | 0x80;
    format!(
        "{:02x}{:02x}{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}{:02x}{:02x}{:02x}{:02x}",
        h[0],h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8],h[9],h[10],h[11],h[12],h[13],h[14],h[15]
    )
}

static JET_COLORS: &[&str] = &[
    "#FF6B35","#E63946","#457B9D","#2A9D8F",
    "#E9C46A","#F4A261","#264653","#6A0572",
];

fn map_event_to_meeting(event: &Event, cal_name: &str, cal_color: &str) -> Option<Meeting> {
    let start_str = event.start.date_time.as_deref()?;
    let start = DateTime::parse_from_rfc3339(start_str).ok()?.with_timezone(&Utc);
    let end = event.end.date_time.as_deref()
        .and_then(|s| DateTime::parse_from_rfc3339(s).ok())
        .map(|dt| dt.with_timezone(&Utc))
        .unwrap_or_else(|| start + chrono::Duration::hours(1));

    let title: String = event.summary.as_deref().unwrap_or("Untitled Meeting").chars().take(40).collect();
    let link = extract_meeting_link(event);

    let h = event.id.bytes().fold(0usize, |acc, b| acc.wrapping_mul(31).wrapping_add(b as usize));
    let jet_color = JET_COLORS[h % JET_COLORS.len()].to_string();

    let is_declined = event.attendees.as_ref().map(|att| {
        att.iter().any(|a| a.is_self == Some(true) && a.response_status.as_deref() == Some("declined"))
    }).unwrap_or(false);
    if is_declined { return None; }

    let is_organizer = event.organizer.as_ref().and_then(|o| o.is_self).unwrap_or(false);
    let attendee_count = event.attendees.as_ref().map(|a| a.len()).unwrap_or(0);

    Some(Meeting {
        id: deterministic_id(&event.id),
        google_event_id: event.id.clone(),
        title,
        start_time: start,
        end_time: end,
        calendar_name: cal_name.to_string(),
        calendar_color: cal_color.to_string(),
        meeting_link: link,
        attendee_count,
        is_recurring: event.recurring_event_id.is_some(),
        is_organizer,
        html_link: event.html_link.clone(),
        status: MeetingStatus::Standby,
        url_opened: false,
        jet_color,
    })
}

// ─── API helpers ──────────────────────────────────────────────────────────────

async fn auth_get<T: for<'de> Deserialize<'de>>(url: &str, token: &str) -> Result<T> {
    let client = reqwest::Client::new();
    let resp = client.get(url).bearer_auth(token).send().await?;
    if !resp.status().is_success() {
        return Err(anyhow::anyhow!("API error: {}", resp.status()));
    }
    Ok(resp.json().await?)
}

// ─── Public API ───────────────────────────────────────────────────────────────

pub async fn fetch_calendar_list(
    auth: SharedAuthState,
    cal_state: SharedCalendarState,
) -> Result<Vec<CalendarMeta>> {
    let token = get_valid_access_token(auth).await?;
    let resp: CalendarListResponse =
        auth_get("https://www.googleapis.com/calendar/v3/users/me/calendarList", &token).await?;

    let items = resp.items.unwrap_or_default();
    let mut state = cal_state.lock().unwrap();

    let calendars: Vec<CalendarMeta> = items
        .iter()
        .map(|e| {
            let summary = e.summary.as_deref().unwrap_or("Calendar").to_string();
            let is_holiday = summary.to_lowercase().contains("holiday")
                || summary.to_lowercase().contains("birthday");
            let is_primary = e.primary.unwrap_or(false);
            let is_enabled = if state.enabled_calendar_ids.is_empty() {
                (is_primary || e.selected.unwrap_or(false)) && !is_holiday
            } else {
                state.enabled_calendar_ids.contains(&e.id)
            };
            CalendarMeta {
                id: e.id.clone(),
                summary,
                background_color: e.background_color.clone().unwrap_or_else(|| "#4285F4".to_string()),
                is_primary,
                is_enabled,
            }
        })
        .collect();

    if state.enabled_calendar_ids.is_empty() {
        state.enabled_calendar_ids = calendars.iter().filter(|c| c.is_enabled).map(|c| c.id.clone()).collect();
    }
    state.calendars = calendars.clone();
    Ok(calendars)
}

pub async fn fetch_today_meetings(
    auth: SharedAuthState,
    cal_state: SharedCalendarState,
) -> Result<Vec<Meeting>> {
    let token = get_valid_access_token(auth).await?;
    let now = Utc::now();
    let today = now.with_timezone(&Local).date_naive();
    let start_of_day = today.and_hms_opt(0, 0, 0).unwrap().and_local_timezone(Local).unwrap().with_timezone(&Utc);
    let end_of_day = (today + chrono::Duration::days(1)).and_hms_opt(0, 0, 0).unwrap().and_local_timezone(Local).unwrap().with_timezone(&Utc);

    let time_min = start_of_day.to_rfc3339();
    let time_max = end_of_day.to_rfc3339();

    let cal_ids: Vec<String> = {
        let s = cal_state.lock().unwrap();
        if s.enabled_calendar_ids.is_empty() {
            s.calendars.iter().filter(|c| c.is_primary).map(|c| c.id.clone()).collect()
        } else {
            s.enabled_calendar_ids.iter().cloned().collect()
        }
    };
    let cal_ids = if cal_ids.is_empty() { vec!["primary".to_string()] } else { cal_ids };

    let cals_snapshot: Vec<CalendarMeta> = cal_state.lock().unwrap().calendars.clone();

    let mut all_meetings: Vec<Meeting> = Vec::new();
    for cal_id in &cal_ids {
        let cal_name = cals_snapshot.iter().find(|c| &c.id == cal_id).map(|c| c.summary.as_str()).unwrap_or("").to_string();
        let cal_color = cals_snapshot.iter().find(|c| &c.id == cal_id).map(|c| c.background_color.as_str()).unwrap_or("#4285F4").to_string();

        let encoded = url::form_urlencoded::byte_serialize(cal_id.as_bytes()).collect::<String>();
        let mut page_token: Option<String> = None;

        loop {
            let mut url = format!(
                "https://www.googleapis.com/calendar/v3/calendars/{}/events?timeMin={}&timeMax={}&singleEvents=true&orderBy=startTime&fields=items(id,summary,start,end,status,attendees,hangoutLink,conferenceData,description,location,htmlLink,recurringEventId,organizer),nextPageToken",
                encoded,
                urlencoding::encode(&time_min),
                urlencoding::encode(&time_max)
            );
            if let Some(pt) = &page_token {
                url.push_str(&format!("&pageToken={}", urlencoding::encode(pt)));
            }

            let resp: EventsResponse = auth_get(&url, &token).await?;
            let items = resp.items.unwrap_or_default();

            for event in &items {
                if event.start.date_time.is_none() { continue; }
                if event.status.as_deref() == Some("cancelled") { continue; }
                if let Some(att) = &event.attendees {
                    if att.iter().any(|a| a.is_self == Some(true) && a.response_status.as_deref() == Some("declined")) {
                        continue;
                    }
                }
                if let Some(end_str) = &event.end.date_time {
                    if let Ok(end) = DateTime::parse_from_rfc3339(end_str) {
                        if end.with_timezone(&Utc) < now { continue; }
                    }
                }
                if let Some(m) = map_event_to_meeting(event, &cal_name, &cal_color) {
                    all_meetings.push(m);
                }
            }

            page_token = resp.next_page_token;
            if page_token.is_none() { break; }
        }
    }

    // Deduplicate by google_event_id
    let mut seen = HashSet::new();
    all_meetings.retain(|m| seen.insert(m.google_event_id.clone()));
    all_meetings.sort_by_key(|m| m.start_time);

    let mut state = cal_state.lock().unwrap();
    state.meetings = all_meetings.clone();
    state.last_sync = Some(now);

    Ok(all_meetings)
}

pub fn toggle_calendar(cal_state: SharedCalendarState, id: &str, enabled: bool) {
    let mut s = cal_state.lock().unwrap();
    if enabled {
        s.enabled_calendar_ids.insert(id.to_string());
    } else {
        s.enabled_calendar_ids.remove(id);
    }
    // Update metadata
    for cal in &mut s.calendars {
        if cal.id == id {
            cal.is_enabled = enabled;
        }
    }
}

pub fn get_last_sync_description(cal_state: &CalendarState) -> String {
    match cal_state.last_sync {
        None => "Never".to_string(),
        Some(sync_time) => {
            let elapsed = (Utc::now() - sync_time).num_seconds();
            if elapsed < 10 { "Just now".to_string() }
            else if elapsed < 60 { format!("{}s ago", elapsed) }
            else if elapsed < 3600 { format!("{}m ago", elapsed / 60) }
            else { format!("{}h ago", elapsed / 3600) }
        }
    }
}
