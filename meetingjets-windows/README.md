# MeetingJets for Windows

A Tauri v2 (Rust + React) port of the macOS MeetingJets app. Functionally identical to the macOS version — same Google Calendar integration, same OAuth flow, same scheduler logic, same Arcade and Sticker themes.

---

## Prerequisites

- **Rust** (stable) — https://rustup.rs/
- **Node.js** 18+ — https://nodejs.org/
- **Tauri CLI v2** — installed via npm (see below)
- **Windows 10/11** (for production); cross-compilation from macOS is possible but untested

---

## Setup

### 1. Credentials

```bash
cp .env.example .env
# Fill in your Google OAuth credentials (same ones as the macOS app)
```

### 2. Google Cloud Console — add Windows redirect URI

> The Windows app uses a loopback HTTP redirect (`http://127.0.0.1:PORT/oauth2callback`) instead of a custom URL scheme. Google auto-allows any port on 127.0.0.1 for desktop apps, so **no additional redirect URI is required** as long as your OAuth client type is **Desktop app**.
>
> If you created the client as "Web application", change it to **Desktop app** or create a new one.

### 3. Install dependencies

```bash
cd meetingjets-windows
npm install
```

---

## Development

```bash
npm run tauri dev
```

This starts Vite (hot-reload React) and the Tauri development shell simultaneously. Three windows open: dock (bottom center), overlay (hidden), popover (hidden — click the tray icon).

---

## Building

```bash
npm run tauri build
```

Outputs:
- `src-tauri/target/release/meetingjets.exe` — standalone executable
- `src-tauri/target/release/bundle/msi/MeetingJets_1.0.0_x64_en-US.msi` — MSI installer
- `src-tauri/target/release/bundle/nsis/MeetingJets_1.0.0_x64-setup.exe` — NSIS installer

---

## Project Structure

```
meetingjets-windows/
├── src-tauri/
│   ├── src/
│   │   ├── main.rs         # App entry, system tray, window setup, scheduler loop
│   │   ├── auth.rs         # Google OAuth 2.0 — same flow as GoogleAuthService.swift
│   │   ├── calendar.rs     # Google Calendar API — same as GoogleCalendarService.swift
│   │   ├── scheduler.rs    # 1-second timer, flight groups, launch logic
│   │   ├── credentials.rs  # Windows Credential Manager via keyring crate
│   │   ├── config.rs       # Google client ID / secret
│   │   └── commands.rs     # All Tauri commands exposed to frontend
│   ├── Cargo.toml
│   ├── tauri.conf.json     # 3 windows: dock, overlay, popover
│   └── build.rs
├── src/
│   ├── components/
│   │   ├── RunwayDock.jsx       # Bottom dock with parked jets + idle bob animation
│   │   ├── FlyingJetOverlay.jsx # Full-screen transparent overlay, formation flight
│   │   ├── TrayPopover.jsx      # System tray popover (radar + status + manifest + settings)
│   │   ├── JetShape.jsx         # SVG jet shapes (fighter jet, paper airplane)
│   │   ├── Radar.jsx            # Canvas radar (military sweep, sketch circle)
│   │   ├── StatusBoard.jsx      # PARKED / AIRBORNE / DEPARTED / CONFLICTS counters
│   │   ├── FlightManifest.jsx   # Meeting list with status, conflict rank badges
│   │   ├── SignInView.jsx        # Google sign-in screen
│   │   ├── CalendarPicker.jsx   # Calendar toggle list
│   │   ├── Settings.jsx         # All settings UI
│   │   └── Particles.jsx        # Particle system (smoke, stars, sparkles…)
│   ├── themes/
│   │   ├── arcade.js            # Arcade theme — all values from ArcadeTheme.swift
│   │   ├── sticker.js           # Sticker theme — all values from StickerTheme.swift
│   │   └── index.js             # Theme manager
│   ├── hooks/
│   │   ├── useAuth.js           # Auth state + sign-in / sign-out
│   │   ├── useCalendar.js       # Calendar fetch, toggle, demo mode
│   │   ├── useScheduler.js      # Scheduler tick events, manual launch
│   │   └── useTheme.js          # Theme context + persistence
│   ├── utils/
│   │   ├── priorityScoring.js   # Meeting priority calculation (mirrors FlightGroup.swift)
│   │   └── linkExtraction.js    # Zoom/Meet/Teams URL regex + time formatting
│   ├── App.jsx                  # Path-based router: / → dock, /overlay, /popover
│   └── main.jsx
├── index.html
├── package.json
├── vite.config.js
└── .env.example
```

---

## Architecture

### Rust ↔ React communication

| Direction | Mechanism | Example |
|---|---|---|
| React → Rust | `invoke('cmd_*')` | `invoke('cmd_sign_in')` |
| Rust → React | `app.emit('event', payload)` | `scheduler-tick`, `jet-fly`, `auth-state-changed` |

### Key Tauri events

| Event | Payload | Who listens |
|---|---|---|
| `scheduler-tick` | Full scheduler snapshot (meetings, counters, manifest) | RunwayDock, TrayPopover |
| `jet-fly` | `{meeting_ids, count}` | FlyingJetOverlay |
| `jet-launch` | `{meeting_ids, titles, colors, is_formation}` | RunwayDock (launch animation) |
| `jet-departed` | `{meeting_ids}` | hooks (marks departed) |
| `meetings-updated` | `[Meeting]` | useCalendar |
| `calendars-updated` | `[CalendarMeta]` | useCalendar |
| `auth-state-changed` | `AuthState` | useAuth |

### Windows-specific

| Feature | Implementation |
|---|---|
| Token storage | `keyring` crate → Windows Credential Manager |
| Launch at login | `winreg` → `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` |
| Taskbar detection | `windows` crate → `SHAppBarMessage(ABM_GETTASKBARPOS)` |
| Overlay click-through | `window.set_ignore_cursor_events(true)` |
| URL opening | `open::that()` → default browser |
| OAuth callback | Local HTTP server on 127.0.0.1:52000-52100 |

---

## Scheduler Logic (mirrors SchedulerService.swift)

1. **1-second Tokio interval** runs `scheduler::tick()`
2. Rebuilds `FlightGroup`s — clusters meetings within 2-minute windows, sorted by priority score
3. Priority scoring: video link (+50), organizer (+30), attendees (×3 cap 30), duration (≤30m: +10, ≤60m: +20), recurring (+5)
4. Triggers launch when `now >= meeting.earliest_start - lead_time`
5. Emits `jet-fly` → FlyingJetOverlay animates fly-across (12s by default)
6. After fly-across, emits `jet-departed` → meetings marked Departed
7. Auto-opens meeting URLs with 2s stagger between formation members

---

## Theme Fidelity

Both themes are translated directly from the Swift source:

| Property | Arcade | Sticker |
|---|---|---|
| Background | `#0a0e27` | `#F2ECD8` |
| Text | `#00FF41` | `#1A1A1A` |
| Accent | `#00FFFF` | `#E8674A` |
| Font | Orbitron + Courier New | Patrick Hand (≈ Marker Felt) |
| Jet shape | Fighter jet | Paper airplane |
| Radar | Military sweep | Sketch circle |
| Particles | Smoke | Stars |
| Launch effect | Explosion 💥 | Perfume puff 🌸 |
| Background FX | Scanlines | Paper texture |

---

## Adding a Theme

1. Create `src/themes/myTheme.js` mirroring the structure of `arcade.js`
2. Add to `ALL_THEMES` in `src/themes/index.js`
3. The Settings UI automatically shows the new theme card
