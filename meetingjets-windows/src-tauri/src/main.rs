#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

mod auth;
mod calendar;
mod commands;
mod config;
mod credentials;
mod scheduler;

use auth::{AuthServiceState, SharedAuthState};
use calendar::{CalendarState, SharedCalendarState};
use scheduler::{SchedulerState, SharedSchedulerState};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tauri::{
    image::Image,
    menu::{MenuBuilder, MenuItemBuilder},
    tray::{MouseButton, TrayIconBuilder, TrayIconEvent},
    App, AppHandle, Emitter, Manager, WindowEvent,
};

fn main() {
    let auth_state: SharedAuthState = Arc::new(Mutex::new(AuthServiceState::default()));
    let cal_state: SharedCalendarState = Arc::new(Mutex::new(CalendarState::default()));
    let sched_state: SharedSchedulerState = Arc::new(Mutex::new(SchedulerState::default()));

    tauri::Builder::default()
        .plugin(tauri_plugin_shell::init())
        .plugin(tauri_plugin_notification::init())
        .manage(auth_state.clone())
        .manage(cal_state.clone())
        .manage(sched_state.clone())
        .invoke_handler(tauri::generate_handler![
            commands::cmd_sign_in,
            commands::cmd_sign_out,
            commands::cmd_get_auth_state,
            commands::cmd_check_initial_auth,
            commands::cmd_fetch_calendars,
            commands::cmd_fetch_meetings,
            commands::cmd_toggle_calendar,
            commands::cmd_get_last_sync,
            commands::cmd_get_scheduler_state,
            commands::cmd_manual_launch,
            commands::cmd_open_meeting_link,
            commands::cmd_update_settings,
            commands::cmd_get_settings,
            commands::cmd_mark_departed,
            commands::cmd_load_demo_meetings,
            commands::cmd_clear_demo_meetings,
            commands::cmd_get_taskbar_info,
            commands::cmd_move_dock_window,
            commands::cmd_set_launch_at_login,
            commands::cmd_get_launch_at_login,
        ])
        .setup(move |app| {
            let app_handle = app.handle().clone();

            // ── System tray ──────────────────────────────────────────────────
            let quit = MenuItemBuilder::with_id("quit", "Quit").build(app)?;
            let refresh = MenuItemBuilder::with_id("refresh", "Refresh Calendar").build(app)?;
            let show_dock = MenuItemBuilder::with_id("show_dock", "Show Runway").build(app)?;
            let about = MenuItemBuilder::with_id("about", "About MeetingJets").build(app)?;

            let tray_menu = MenuBuilder::new(app)
                .items(&[&show_dock, &refresh, &about, &quit])
                .build()?;

            TrayIconBuilder::new()
                .menu(&tray_menu)
                .tooltip("MeetingJets")
                .icon(tray_icon(app))
                .on_menu_event(move |app, event| match event.id().as_ref() {
                    "quit" => app.exit(0),
                    "refresh" => { let _ = app.emit("cmd-refresh", ()); }
                    "show_dock" => {
                        if let Some(w) = app.get_webview_window("dock") {
                            let _ = w.show();
                            let _ = w.set_focus();
                        }
                    }
                    "about" => { let _ = app.emit("cmd-show-about", ()); }
                    _ => {}
                })
                .on_tray_icon_event(|tray, event| {
                    if let TrayIconEvent::Click { button: MouseButton::Left, .. } = event {
                        let app = tray.app_handle();
                        toggle_popover(app);
                    }
                })
                .build(app)?;

            // ── Initial dock position ────────────────────────────────────────
            position_dock_window(app.handle());

            // ── Click-through for overlay ────────────────────────────────────
            if let Some(overlay) = app.get_webview_window("overlay") {
                let _ = overlay.set_ignore_cursor_events(true);
            }

            // ── Auth check on startup ────────────────────────────────────────
            let auth_clone = auth_state.clone();
            let app2 = app_handle.clone();
            tokio::spawn(async move {
                let state = auth::check_initial_auth(auth_clone).await;
                let _ = app2.emit("auth-state-changed", state);
            });

            // ── 1-second scheduler tick ──────────────────────────────────────
            let app3 = app_handle.clone();
            let cal_c = cal_state.clone();
            let sched_c = sched_state.clone();
            tokio::spawn(async move {
                let mut interval = tokio::time::interval(Duration::from_secs(1));
                loop {
                    interval.tick().await;
                    scheduler::tick(&app3, &cal_c, &sched_c);
                }
            });

            // ── 60-second calendar sync ──────────────────────────────────────
            let app4 = app_handle.clone();
            let auth_c2 = auth_state.clone();
            let cal_c2 = cal_state.clone();
            tokio::spawn(async move {
                // initial full fetch — wait 2 s for auth to settle
                tokio::time::sleep(Duration::from_secs(2)).await;
                do_full_fetch(&app4, auth_c2.clone(), cal_c2.clone()).await;

                let mut interval = tokio::time::interval(Duration::from_secs(60));
                interval.tick().await; // skip first immediate tick
                loop {
                    interval.tick().await;
                    do_full_fetch(&app4, auth_c2.clone(), cal_c2.clone()).await;
                }
            });

            Ok(())
        })
        .on_window_event(|window, event| {
            match window.label() {
                // Keep the app alive in the tray when the dock is dismissed
                "dock" => {
                    if let WindowEvent::CloseRequested { api, .. } = event {
                        api.prevent_close();
                        let _ = window.hide();
                    }
                }
                // Hide popover when it loses focus
                "popover" => {
                    if let WindowEvent::Focused(false) = event {
                        let _ = window.hide();
                    }
                }
                _ => {}
            }
        })
        .run(tauri::generate_context!())
        .expect("error while running MeetingJets");
}

/// `default_window_icon()` is often `None` on Windows release builds — fall back to the
/// embedded tray PNG so setup never panics and kills the process.
fn tray_icon(app: &App) -> Image<'static> {
    if let Some(icon) = app.default_window_icon() {
        return icon.clone().to_owned();
    }

    Image::from_bytes(include_bytes!("../icons/tray-icon.png"))
        .expect("embedded tray-icon.png is invalid")
        .to_owned()
}

fn toggle_popover(app: &AppHandle) {
    if let Some(popover) = app.get_webview_window("popover") {
        if popover.is_visible().unwrap_or(false) {
            let _ = popover.hide();
        } else {
            position_popover(app);
            let _ = popover.show();
            let _ = popover.set_focus();
        }
    }
}

fn position_popover(app: &AppHandle) {
    if let Some(popover) = app.get_webview_window("popover") {
        if let Ok(monitor) = popover.primary_monitor() {
            if let Some(monitor) = monitor {
                let size = monitor.size();
                let sf = monitor.scale_factor();
                let screen_w = (size.width as f64 / sf) as i32;
                let screen_h = (size.height as f64 / sf) as i32;
                let pop_w = 380i32;
                let pop_h = 580i32;
                // Position near bottom-right (above taskbar)
                let x = screen_w - pop_w - 16;
                let y = screen_h - pop_h - 60;
                let _ = popover.set_position(tauri::PhysicalPosition::new(
                    (x as f64 * sf) as i32,
                    (y as f64 * sf) as i32,
                ));
            }
        }
    }
}

fn position_dock_window(app: &AppHandle) {
    if let Some(dock) = app.get_webview_window("dock") {
        if let Ok(Some(monitor)) = dock.primary_monitor() {
            let size = monitor.size();
            let sf = monitor.scale_factor();
            let screen_w = size.width as f64;
            let screen_h = size.height as f64;
            let dock_w = 700.0f64 * sf;
            let dock_h = 130.0f64 * sf;
            let taskbar_h = get_taskbar_height_physical();

            let x = ((screen_w - dock_w) / 2.0) as i32;
            let y = (screen_h - dock_h - taskbar_h) as i32;
            let _ = dock.set_position(tauri::PhysicalPosition::new(x, y));
            let _ = dock.show();
        }
    }
}

fn get_taskbar_height_physical() -> f64 {
    #[cfg(target_os = "windows")]
    {
        use std::mem;
        use windows::Win32::Foundation::HWND;
        use windows::Win32::UI::Shell::{ABM_GETTASKBARPOS, APPBARDATA, SHAppBarMessage};
        let mut abd: APPBARDATA = unsafe { mem::zeroed() };
        abd.cbSize = mem::size_of::<APPBARDATA>() as u32;
        abd.hWnd = HWND(std::ptr::null_mut());
        unsafe { SHAppBarMessage(ABM_GETTASKBARPOS, &mut abd) };
        (abd.rc.bottom - abd.rc.top).abs() as f64
    }
    #[cfg(not(target_os = "windows"))]
    48.0
}

async fn do_full_fetch(
    app: &AppHandle,
    auth: SharedAuthState,
    cal: SharedCalendarState,
) {
    // Only fetch if signed in
    let is_signed_in = matches!(
        auth.lock().unwrap().auth_state,
        auth::AuthState::SignedIn { .. }
    );
    if !is_signed_in { return; }

    if let Ok(calendars) = calendar::fetch_calendar_list(auth.clone(), cal.clone()).await {
        let _ = app.emit("calendars-updated", &calendars);
    }
    if let Ok(meetings) = calendar::fetch_today_meetings(auth.clone(), cal.clone()).await {
        let _ = app.emit("meetings-updated", &meetings);
    }
}
