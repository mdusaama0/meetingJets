use crate::auth::{self, AuthState, SharedAuthState};
use crate::calendar::{self, CalendarMeta, Meeting, SharedCalendarState};
use crate::scheduler::{self, FlightGroup, ManifestItem, SchedulerSettings, SharedSchedulerState};
use serde::{Deserialize, Serialize};
use tauri::{AppHandle, Manager, State};

// ─── Auth commands ────────────────────────────────────────────────────────────

#[tauri::command]
pub async fn cmd_sign_in(auth: State<'_, SharedAuthState>) -> Result<AuthState, String> {
    auth::sign_in(auth.inner().clone()).await.map_err(|e| e.to_string())
}

#[tauri::command]
pub async fn cmd_sign_out(auth: State<'_, SharedAuthState>) -> Result<AuthState, String> {
    Ok(auth::sign_out(auth.inner().clone()).await)
}

#[tauri::command]
pub async fn cmd_get_auth_state(auth: State<'_, SharedAuthState>) -> Result<AuthState, String> {
    Ok(auth.lock().unwrap().auth_state.clone())
}

#[tauri::command]
pub async fn cmd_check_initial_auth(auth: State<'_, SharedAuthState>) -> Result<AuthState, String> {
    Ok(auth::check_initial_auth(auth.inner().clone()).await)
}

// ─── Calendar commands ────────────────────────────────────────────────────────

#[tauri::command]
pub async fn cmd_fetch_calendars(
    auth: State<'_, SharedAuthState>,
    cal: State<'_, SharedCalendarState>,
) -> Result<Vec<CalendarMeta>, String> {
    calendar::fetch_calendar_list(auth.inner().clone(), cal.inner().clone())
        .await
        .map_err(|e| e.to_string())
}

#[tauri::command]
pub async fn cmd_fetch_meetings(
    auth: State<'_, SharedAuthState>,
    cal: State<'_, SharedCalendarState>,
) -> Result<Vec<Meeting>, String> {
    calendar::fetch_today_meetings(auth.inner().clone(), cal.inner().clone())
        .await
        .map_err(|e| e.to_string())
}

#[tauri::command]
pub async fn cmd_toggle_calendar(
    id: String,
    enabled: bool,
    cal: State<'_, SharedCalendarState>,
) -> Result<(), String> {
    calendar::toggle_calendar(cal.inner().clone(), &id, enabled);
    Ok(())
}

#[tauri::command]
pub async fn cmd_get_last_sync(cal: State<'_, SharedCalendarState>) -> Result<String, String> {
    let s = cal.lock().unwrap();
    Ok(calendar::get_last_sync_description(&s))
}

// ─── Scheduler commands ───────────────────────────────────────────────────────

#[derive(Serialize, Deserialize)]
#[allow(dead_code)]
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

#[tauri::command]
pub async fn cmd_get_scheduler_state(
    cal: State<'_, SharedCalendarState>,
    sched: State<'_, SharedSchedulerState>,
) -> Result<serde_json::Value, String> {
    let meetings = cal.lock().unwrap().meetings.clone();
    let (flight_groups, countdown) = {
        let s = sched.lock().unwrap();
        (s.flight_groups.clone(), s.next_launch_countdown)
    };

    let parked = meetings.iter().filter(|m| m.status == crate::calendar::MeetingStatus::Standby).count();
    let airborne = meetings.iter().filter(|m| matches!(m.status, crate::calendar::MeetingStatus::Airborne | crate::calendar::MeetingStatus::Launching)).count();
    let completed = meetings.iter().filter(|m| matches!(m.status, crate::calendar::MeetingStatus::Departed | crate::calendar::MeetingStatus::Missed)).count();
    let conflicts = flight_groups.iter().filter(|g| g.is_conflict() && !g.launched).count();
    let manifest = scheduler::build_manifest_items(&meetings, &flight_groups);

    Ok(serde_json::json!({
        "meetings": meetings,
        "flight_groups": flight_groups,
        "next_launch_countdown": countdown,
        "parked_count": parked,
        "airborne_count": airborne,
        "completed_count": completed,
        "conflict_count": conflicts,
        "manifest": manifest,
    }))
}

#[tauri::command]
pub async fn cmd_manual_launch(
    meeting_id: String,
    cal: State<'_, SharedCalendarState>,
) -> Result<(), String> {
    let mut cs = cal.lock().unwrap();
    if let Some(m) = cs.meetings.iter_mut().find(|m| m.id == meeting_id) {
        m.status = crate::calendar::MeetingStatus::Launching;
    }
    Ok(())
}

#[tauri::command]
pub async fn cmd_open_meeting_link(
    meeting_id: String,
    cal: State<'_, SharedCalendarState>,
) -> Result<(), String> {
    let link = {
        let cs = cal.lock().unwrap();
        cs.meetings.iter().find(|m| m.id == meeting_id).and_then(|m| m.meeting_link.clone())
    };
    if let Some(url) = link {
        open::that(&url).map_err(|e| e.to_string())?;
    }
    Ok(())
}

#[tauri::command]
pub async fn cmd_update_settings(
    settings: SchedulerSettings,
    sched: State<'_, SharedSchedulerState>,
) -> Result<(), String> {
    sched.lock().unwrap().settings = settings;
    Ok(())
}

#[tauri::command]
pub async fn cmd_get_settings(
    sched: State<'_, SharedSchedulerState>,
) -> Result<SchedulerSettings, String> {
    Ok(sched.lock().unwrap().settings.clone())
}

#[tauri::command]
pub async fn cmd_mark_departed(
    meeting_id: String,
    cal: State<'_, SharedCalendarState>,
) -> Result<(), String> {
    let mut cs = cal.lock().unwrap();
    if let Some(m) = cs.meetings.iter_mut().find(|m| m.id == meeting_id) {
        m.status = crate::calendar::MeetingStatus::Departed;
    }
    Ok(())
}

// ─── Demo mode ────────────────────────────────────────────────────────────────

#[tauri::command]
pub async fn cmd_load_demo_meetings(
    cal: State<'_, SharedCalendarState>,
) -> Result<Vec<Meeting>, String> {
    let demos = scheduler::build_demo_meetings();
    let mut cs = cal.lock().unwrap();
    cs.meetings = demos.clone();
    Ok(demos)
}

#[tauri::command]
pub async fn cmd_clear_demo_meetings(
    cal: State<'_, SharedCalendarState>,
) -> Result<(), String> {
    let mut cs = cal.lock().unwrap();
    cs.meetings.clear();
    Ok(())
}

// ─── Windows-specific ─────────────────────────────────────────────────────────

#[tauri::command]
pub async fn cmd_move_dock_window(app: AppHandle, y: i32) -> Result<(), String> {
    let dock = app
        .get_webview_window("dock")
        .ok_or_else(|| "dock window not found".to_string())?;
    let pos = dock.outer_position().map_err(|e| e.to_string())?;
    dock.set_position(tauri::PhysicalPosition::new(pos.x, y))
        .map_err(|e| e.to_string())
}

#[tauri::command]
pub async fn cmd_get_taskbar_info() -> Result<serde_json::Value, String> {
    #[cfg(target_os = "windows")]
    {
        use windows::Win32::UI::Shell::{SHAppBarMessage, ABM_GETTASKBARPOS, APPBARDATA};
        use windows::Win32::Foundation::HWND;
        use std::mem;

        let mut abd: APPBARDATA = unsafe { mem::zeroed() };
        abd.cbSize = mem::size_of::<APPBARDATA>() as u32;
        abd.hWnd = HWND(std::ptr::null_mut());

        unsafe { SHAppBarMessage(ABM_GETTASKBARPOS, &mut abd) };

        let rc = abd.rc;
        let height = (rc.bottom - rc.top).abs();
        let width  = (rc.right - rc.left).abs();
        let is_bottom = rc.top > 0 && rc.bottom > rc.top;

        return Ok(serde_json::json!({
            "height": height,
            "width": width,
            "left": rc.left,
            "top": rc.top,
            "right": rc.right,
            "bottom": rc.bottom,
            "position": if is_bottom { "bottom" } else { "top" }
        }));
    }
    #[cfg(not(target_os = "windows"))]
    Ok(serde_json::json!({ "height": 40, "position": "bottom" }))
}

#[tauri::command]
#[allow(unused_variables)]
pub async fn cmd_set_launch_at_login(enabled: bool) -> Result<(), String> {
    #[cfg(target_os = "windows")]
    {
        use winreg::enums::*;
        use winreg::RegKey;

        let hkcu = RegKey::predef(HKEY_CURRENT_USER);
        let run_key = hkcu
            .open_subkey_with_flags("Software\\Microsoft\\Windows\\CurrentVersion\\Run", KEY_WRITE)
            .map_err(|e| e.to_string())?;

        if enabled {
            let exe_path = std::env::current_exe().map_err(|e| e.to_string())?;
            run_key.set_value("MeetingJets", &exe_path.to_string_lossy().as_ref())
                .map_err(|e| e.to_string())?;
        } else {
            let _ = run_key.delete_value("MeetingJets");
        }
    }
    Ok(())
}

#[tauri::command]
pub async fn cmd_get_launch_at_login() -> Result<bool, String> {
    #[cfg(target_os = "windows")]
    {
        use winreg::enums::*;
        use winreg::RegKey;

        let hkcu = RegKey::predef(HKEY_CURRENT_USER);
        if let Ok(run_key) = hkcu.open_subkey("Software\\Microsoft\\Windows\\CurrentVersion\\Run") {
            let val: Result<String, _> = run_key.get_value("MeetingJets");
            return Ok(val.is_ok());
        }
        return Ok(false);
    }
    #[cfg(not(target_os = "windows"))]
    Ok(false)
}
