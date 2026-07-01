use crate::calendar::{Meeting, MeetingStatus, SharedCalendarState};
use serde::{Deserialize, Serialize};
use std::collections::HashSet;
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tauri::{AppHandle, Emitter};
use chrono::Utc;

// ─── Settings ─────────────────────────────────────────────────────────────────

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SchedulerSettings {
    pub lead_time_secs: i64,        // 0, 30, 60, 120, 300
    pub fly_enabled: bool,
    pub auto_join: bool,
    pub auto_join_timing: AutoJoinTiming,
    pub fly_speed_override: f64,    // 0 = use theme default (12s)
}

impl Default for SchedulerSettings {
    fn default() -> Self {
        Self {
            lead_time_secs: 60,
            fly_enabled: true,
            auto_join: true,
            auto_join_timing: AutoJoinTiming::OnTime,
            fly_speed_override: 0.0,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub enum AutoJoinTiming {
    OnTime,
    ThirtySecondsLate,
    ManualOnly,
}

// ─── Flight group ─────────────────────────────────────────────────────────────

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct FlightGroup {
    pub id: String,
    pub meetings: Vec<Meeting>,    // sorted by priority descending; lead jet first
    pub earliest_start_secs: i64, // unix timestamp
    pub launched: bool,
}

impl FlightGroup {
    pub fn is_conflict(&self) -> bool { self.meetings.len() > 1 }
}

// ─── Manifest item ────────────────────────────────────────────────────────────

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(tag = "type")]
pub enum ManifestItem {
    GroupHeader { warning_text: String },
    Meeting { meeting: Meeting, priority_rank: Option<usize> },
}

// ─── Scheduler state ─────────────────────────────────────────────────────────

pub struct SchedulerState {
    pub settings: SchedulerSettings,
    pub flight_groups: Vec<FlightGroup>,
    pub next_launch_countdown: f64,
    pub url_opened: HashSet<String>, // google_event_ids that have had URL opened
}

impl Default for SchedulerState {
    fn default() -> Self {
        Self {
            settings: SchedulerSettings::default(),
            flight_groups: Vec::new(),
            next_launch_countdown: 0.0,
            url_opened: HashSet::new(),
        }
    }
}

pub type SharedSchedulerState = Arc<Mutex<SchedulerState>>;

// ─── Demo meetings ────────────────────────────────────────────────────────────

pub fn build_demo_meetings() -> Vec<Meeting> {
    let now = Utc::now();
    let names = ["Sprint Planning","Design Review","Eng Standup","1:1 w/ Maya","Customer Discovery","All-Hands Townhall"];
    let colors = ["#FF6B35","#E63946","#457B9D","#2A9D8F","#E9C46A","#F4A261"];

    names.iter().enumerate().map(|(i, name)| {
        let start = now + chrono::Duration::seconds((i as i64 + 1) * 60);
        Meeting {
            id: format!("demo-{}", i),
            google_event_id: format!("demo-{}", i),
            title: name.to_string(),
            start_time: start,
            end_time: start + chrono::Duration::hours(1),
            calendar_name: "Demo Calendar".to_string(),
            calendar_color: "#4285F4".to_string(),
            meeting_link: if i % 2 == 0 { Some("https://meet.google.com/abc-defg-hij".to_string()) } else { None },
            attendee_count: (i + 1) * 2,
            is_recurring: i == 2,
            is_organizer: i == 0,
            html_link: None,
            status: MeetingStatus::Standby,
            url_opened: false,
            jet_color: colors[i % colors.len()].to_string(),
        }
    }).collect()
}

// ─── Group builder ────────────────────────────────────────────────────────────

fn deterministic_group_id(ids: &[String]) -> String {
    let mut sorted = ids.to_vec();
    sorted.sort();
    let joined = sorted.join("|");
    let mut h = [0u8; 8];
    for (i, byte) in joined.bytes().enumerate() {
        h[i % 8] ^= byte;
        h[(i + 3) % 8] = h[(i + 3) % 8].wrapping_add(byte);
    }
    format!("{:02x}{:02x}{:02x}{:02x}-{:02x}{:02x}-{:02x}{:02x}", h[0],h[1],h[2],h[3],h[4],h[5],h[6],h[7])
}

pub fn rebuild_flight_groups(meetings: &[Meeting], existing_groups: &[FlightGroup]) -> Vec<FlightGroup> {
    // Collect standby meetings as references, sort by start time.
    let mut sorted_standby: Vec<&Meeting> = meetings.iter()
        .filter(|m| m.status == MeetingStatus::Standby)
        .collect();
    sorted_standby.sort_by_key(|m| m.start_time);

    let mut groups: Vec<FlightGroup> = Vec::new();
    // Use String keys so we don't hold refs into locally-cloned Meeting values.
    let mut assigned: HashSet<String> = HashSet::new();

    for anchor in sorted_standby.iter().copied() {  // anchor: &Meeting
        if assigned.contains(&anchor.google_event_id) { continue; }

        // .copied() flattens &&Meeting → &Meeting from the iterator.
        let cluster: Vec<&Meeting> = sorted_standby.iter()
            .copied()
            .filter(|m| {
                !assigned.contains(&m.google_event_id) &&
                (m.start_time - anchor.start_time).num_seconds().abs() < 120
            })
            .collect();

        let earliest = cluster.iter().map(|m| m.start_time).min().unwrap_or(anchor.start_time);
        let mut sorted_cluster: Vec<Meeting> = cluster.iter().map(|m| (*m).clone()).collect();
        sorted_cluster.sort_by(|a, b| b.priority_score().cmp(&a.priority_score()));

        let ids: Vec<String> = sorted_cluster.iter().map(|m| m.id.clone()).collect();
        let gid = deterministic_group_id(&ids);
        let was_launched = existing_groups.iter().find(|g| g.id == gid).map(|g| g.launched).unwrap_or(false);

        for m in &cluster {
            assigned.insert(m.google_event_id.clone());
        }

        groups.push(FlightGroup {
            id: gid,
            meetings: sorted_cluster,
            earliest_start_secs: earliest.timestamp(),
            launched: was_launched,
        });
    }

    groups
}

pub fn build_manifest_items(meetings: &[Meeting], flight_groups: &[FlightGroup]) -> Vec<ManifestItem> {
    let mut items: Vec<ManifestItem> = Vec::new();
    let sorted_groups = {
        let mut g = flight_groups.to_vec();
        g.sort_by_key(|g| g.earliest_start_secs);
        g
    };

    for group in &sorted_groups {
        let live: Vec<Meeting> = group.meetings.iter()
            .filter_map(|gm| meetings.iter().find(|m| m.id == gm.id).cloned())
            .collect();
        if live.is_empty() { continue; }

        if group.is_conflict() {
            items.push(ManifestItem::GroupHeader { warning_text: "⚠️ Same time".to_string() });
            for (rank, m) in live.iter().enumerate() {
                items.push(ManifestItem::Meeting { meeting: m.clone(), priority_rank: Some(rank + 1) });
            }
        } else if let Some(m) = live.first() {
            items.push(ManifestItem::Meeting { meeting: m.clone(), priority_rank: None });
        }
    }

    // Departed/missed at bottom
    for m in meetings.iter().filter(|m| m.status == MeetingStatus::Departed || m.status == MeetingStatus::Missed) {
        items.push(ManifestItem::Meeting { meeting: m.clone(), priority_rank: None });
    }

    items
}

// ─── Scheduler tick ───────────────────────────────────────────────────────────

#[derive(Debug, Clone, Serialize)]
pub struct SchedulerSnapshot {
    pub meetings: Vec<Meeting>,
    pub flight_groups: Vec<FlightGroup>,
    pub next_launch_countdown: f64,
    pub parked_count: usize,
    pub airborne_count: usize,
    pub completed_count: usize,
    pub conflict_count: usize,
    pub manifest: Vec<ManifestItem>,
}

pub fn tick(
    app: &AppHandle,
    cal_state: &SharedCalendarState,
    sched_state: &SharedSchedulerState,
) {
    let now = Utc::now();
    let now_ts = now.timestamp();

    let (lead_time, fly_enabled, auto_join, auto_join_timing) = {
        let s = sched_state.lock().unwrap();
        (
            s.settings.lead_time_secs,
            s.settings.fly_enabled,
            s.settings.auto_join,
            s.settings.auto_join_timing.clone(),
        )
    };

    // Grab meetings from calendar state
    let mut meetings: Vec<Meeting> = cal_state.lock().unwrap().meetings.clone();

    // Rebuild flight groups
    let existing_groups = sched_state.lock().unwrap().flight_groups.clone();
    let mut flight_groups = rebuild_flight_groups(&meetings, &existing_groups);

    // Countdown
    let next_launch_countdown = meetings.iter()
        .filter(|m| m.status == MeetingStatus::Standby)
        .min_by_key(|m| m.start_time)
        .map(|m| ((m.start_time.timestamp() - lead_time) - now_ts).max(0) as f64)
        .unwrap_or(0.0);

    // ── Launch flight groups ───────────────────────────────────────────────────
    let mut to_launch: Vec<Vec<Meeting>> = Vec::new();

    for group in &mut flight_groups {
        if group.launched { continue; }
        let trigger = group.earliest_start_secs - lead_time;
        if now_ts < trigger { continue; }

        let members: Vec<Meeting> = group.meetings.iter()
            .filter_map(|gm| meetings.iter().find(|m| m.id == gm.id && m.status == MeetingStatus::Standby).cloned())
            .collect();

        if members.is_empty() {
            group.launched = true;
            continue;
        }

        group.launched = true;
        to_launch.push(members);
    }

    for formation in to_launch {
        // Mark all as launching in meetings
        for gm in &formation {
            if let Some(m) = meetings.iter_mut().find(|m| m.id == gm.id) {
                m.status = MeetingStatus::Launching;
            }
        }

        if fly_enabled {
            let ids: Vec<String> = formation.iter().map(|m| m.id.clone()).collect();
            let titles: Vec<String> = formation.iter().map(|m| m.title.clone()).collect();
            let colors: Vec<String> = formation.iter().map(|m| m.jet_color.clone()).collect();
            let _ = app.emit("jet-launch", serde_json::json!({
                "meeting_ids": ids,
                "titles": titles,
                "colors": colors,
                "is_formation": formation.len() > 1
            }));

            // After brief delay, mark airborne
            let ids_clone = ids.clone();
            let _ = app.emit("jet-fly", serde_json::json!({
                "meeting_ids": ids_clone,
                "count": formation.len()
            }));
        }

        // Mark airborne
        for gm in &formation {
            if let Some(m) = meetings.iter_mut().find(|m| m.id == gm.id) {
                m.status = MeetingStatus::Airborne;
            }
        }

        // Schedule departed
        let ids: Vec<String> = formation.iter().map(|m| m.id.clone()).collect();
        let app2 = app.clone();
        tokio::spawn(async move {
            tokio::time::sleep(Duration::from_secs(14)).await;
            let _ = app2.emit("jet-departed", serde_json::json!({ "meeting_ids": ids }));
        });
    }

    // ── URL auto-open ──────────────────────────────────────────────────────────
    if auto_join {
        let mut url_opened_ids: HashSet<String> = sched_state.lock().unwrap().url_opened.clone();
        let mut delay_secs = 0u64;

        for group in &flight_groups {
            for m in &group.meetings {
                if url_opened_ids.contains(&m.google_event_id) { continue; }

                let trigger = match auto_join_timing {
                    AutoJoinTiming::OnTime => m.start_time.timestamp(),
                    AutoJoinTiming::ThirtySecondsLate => m.start_time.timestamp() + 30,
                    AutoJoinTiming::ManualOnly => continue,
                };

                if now_ts >= trigger {
                    url_opened_ids.insert(m.google_event_id.clone());
                    if let Some(link) = &m.meeting_link {
                        let link = link.clone();
                        let d = delay_secs;
                        tokio::spawn(async move {
                            tokio::time::sleep(Duration::from_secs(d * 2)).await;
                            let _ = open::that(&link);
                        });
                        delay_secs += 1;
                    }
                }
            }
        }

        sched_state.lock().unwrap().url_opened = url_opened_ids;
    }

    // ── Write back state & emit snapshot ──────────────────────────────────────
    {
        let mut cs = cal_state.lock().unwrap();
        cs.meetings = meetings.clone();
    }
    {
        let mut ss = sched_state.lock().unwrap();
        ss.flight_groups = flight_groups.clone();
        ss.next_launch_countdown = next_launch_countdown;
    }

    let parked = meetings.iter().filter(|m| m.status == MeetingStatus::Standby).count();
    let airborne = meetings.iter().filter(|m| matches!(m.status, MeetingStatus::Airborne | MeetingStatus::Launching)).count();
    let completed = meetings.iter().filter(|m| matches!(m.status, MeetingStatus::Departed | MeetingStatus::Missed)).count();
    let conflicts = flight_groups.iter().filter(|g| g.is_conflict() && !g.launched).count();
    let manifest = build_manifest_items(&meetings, &flight_groups);

    let snapshot = SchedulerSnapshot {
        meetings,
        flight_groups,
        next_launch_countdown,
        parked_count: parked,
        airborne_count: airborne,
        completed_count: completed,
        conflict_count: conflicts,
        manifest,
    };

    let _ = app.emit("scheduler-tick", snapshot);
}
