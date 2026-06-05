# MeetingJets ✈️

![Build](https://github.com/mdusaama0/meetingJets/actions/workflows/build.yml/badge.svg)

A macOS menu-bar app (and Windows Tauri app) that turns your Google Calendar meetings into animated jets. When it's time to join a call, your jet takes off across the screen — with particle trails, formation flights for back-to-back meetings, and fully customisable visual themes.

---

## Features

### Meeting Visualisation
- Every upcoming meeting appears as a parked jet on a **runway dock** (left, right, top, or bottom of your screen)
- Jets display idle animations (bob, sway, wiggle) while waiting
- Hover over any jet to see the meeting title, time, and attendee count in a tooltip

### Launch Animations
- Jets fly across the full screen at a configurable lead time before each meeting
- **Formation flights** for overlapping meetings — the highest-priority meeting leads, others follow in formation
- **Particle trails** follow the jets (smoke, hearts, sparkles, petals, stars, and more depending on theme)
- **Launch effects** fire at takeoff (explosion, glitter, petal scatter, etc.)

### Conflict Detection & Priority Scoring
When two meetings overlap within 2 minutes, MeetingJets ranks them automatically:

| Signal | Weight |
|---|---|
| Has a video link (Meet, Zoom, Teams, Webex…) | High |
| You are the organiser | High |
| Number of attendees | Medium |
| Short meeting (≤ 30 min) | Medium |
| Recurring event | Low |

The highest-priority meeting leads the formation and its link is auto-opened first.

### Google Calendar Integration
- Sign in once with your Google account via OAuth 2.0
- Select which calendars to show from the settings panel
- Events sync automatically every 60 seconds
- Notifications for rescheduled meetings
- Zero data stored on any external server — everything stays on your Mac

### Themes
| Theme | Style |
|---|---|
| **Arcade** | Green-on-black 80s retro, fighter jet, military radar, scanlines background |
| **Sticker** | Warm cream & terracotta, paper airplane, sketch radar, paper texture |

More themes are in development (Synthwave, Kawaii, Witchy, Pokemon, Corporate, and others).

### Customisation Options
- **Jet shapes:** fighter jet, paper airplane, origami crane, bow, cat, pokeball, cupcake, broomstick, pixel plane, pencil doodle
- **Runway (dock):** 12 display styles
- **Radar:** 10 styles (military sweep, crystal ball, cookie, vanity mirror, yarn ball, enso circle…)
- **Banner:** 10 styles shown on flying jets (military flag, neon sign, sticky note, speech bubble, scroll…)
- **Lead time:** how many seconds before a meeting the jet launches (0–300 s)
- **Auto-join:** open the meeting link automatically on time, 30 s late, or manually
- **Dock position:** left · right · top · bottom
- **Launch at login**
- **Demo mode** — see all animations without signing in

---

## Requirements

- macOS 13.0 or later
- A Google account with Google Calendar
- Xcode 15+ (to build from source)

---

## Getting Started

### 1. Clone the repo

```bash
git clone <repo-url>
cd MeetingJets
```

### 2. Configure credentials

```bash
cp .env.example .env
```

Open `.env` and fill in your Google OAuth credentials. You can create them in the [Google Cloud Console](https://console.cloud.google.com/apis/credentials):

1. Create a project (or use an existing one)
2. Enable the **Google Calendar API**
3. Create an **OAuth 2.0 Client ID** → type: **Desktop app**
4. Copy the Client ID and Client Secret into `.env`

```
GOOGLE_CLIENT_ID=YOUR_CLIENT_ID.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=YOUR_CLIENT_SECRET
```

### 3. Open in Xcode and run

```bash
open MeetingJets.xcodeproj
```

Press **⌘R** to build and run. The app appears in the menu bar.

> **Note:** The `.env` file is git-ignored and must never be committed. The app will crash with a clear error message if the file is missing.

---

## Usage

1. **Sign in** — click the menu-bar icon and sign in with Google
2. **Pick calendars** — open Settings → Calendars and toggle which calendars to show
3. **Watch the runway** — your upcoming meetings appear as jets on the dock
4. **Jets launch automatically** at your configured lead time before each meeting
5. **Click a jet** on the dock to open its meeting link immediately
6. **Right-click** a jet to trigger the fly animation manually without joining

### Demo Mode

Don't want to sign in yet? Open Settings → Data and enable **Demo Data**. Six synthetic meetings (including an overlap scenario) will populate the runway so you can explore all animations.

---

## Project Structure

```
MeetingJets/
├── .env.example              # Credential template — copy to .env
├── MeetingJets.xcodeproj/
└── MeetingJets/
    ├── Config.swift          # Reads .env, exposes GoogleConfig
    ├── MeetingJetsApp.swift  # App entry point & delegate
    ├── Models/               # Data structs (Meeting, FlightGroup, CalendarEvent…)
    ├── Services/             # Business logic (auth, calendar sync, scheduler, window management)
    ├── Views/                # SwiftUI views + particle/launch/background effects
    ├── Shapes/               # Jet shape definitions & idle animations
    └── Themes/               # Visual theme implementations
```

### Key Services

| File | Responsibility |
|---|---|
| `GoogleAuthService.swift` | OAuth 2.0 flow with local callback server on port 52000–52100 |
| `GoogleCalendarService.swift` | Event fetching, caching, conflict detection, meeting-link parsing |
| `SchedulerService.swift` | 1-second timer; manages launch timing and auto-join |
| `WindowManager.swift` | Four NSPanels: dock, menu-bar popover, full-screen overlay, tooltip |
| `ThemeManager.swift` | Theme selection and font resolution |
| `AppSettings.swift` | UserDefaults persistence for all user preferences |
| `KeychainHelper.swift` | Secure storage of OAuth refresh tokens |

---

## Security

- **No hardcoded credentials** — secrets live only in `.env` (git-ignored)
- **OAuth 2.0 with PKCE-compatible flow** — only `calendar.readonly` and `userinfo.email` scopes
- **Keychain storage** — refresh tokens are stored in the macOS Keychain, not UserDefaults or disk
- **Read-only calendar access** — the app never creates, modifies, or deletes calendar events
- **Sandboxed** — runs under macOS App Sandbox with only network client/server entitlements

---

## Architecture

- **No external dependencies** — 100% native Apple frameworks (SwiftUI, AppKit, Combine, Network, ServiceManagement, Security, UserNotifications)
- **MVVM-lite** with Combine for reactive state
- **Timer-driven scheduling** — `SchedulerService` runs a 1-second tick to manage all launch logic
- **Deterministic UUIDs** — Meeting IDs are derived from Google event IDs for stable SwiftUI identity across refreshes

---

## Contributing / Extending

### Adding a theme
1. Create `Themes/MyTheme.swift` conforming to the `AppTheme` protocol
2. Add it to `ThemeManager.allThemes`
3. Optionally add a custom menu-bar popover case in `MenuBarPopoverView.swift`

### Adding a jet shape
1. Add a case to `JetShapeType` in `JetShape.swift`
2. Implement the `view(color:size:)` and `shape` properties

### Adding an effect
- **Particle type:** add a case to `ParticleType` in `ParticleTrailView.swift`
- **Launch effect:** add a case to `LaunchEffectType` in `LaunchEffectView.swift`
- **Background effect:** add a case to `BackgroundEffectType` in `BackgroundEffectView.swift`

---

## License

MIT
