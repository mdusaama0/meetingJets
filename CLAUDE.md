# MeetingJets — Claude Code Guide

## Project Overview

MeetingJets is a macOS menu-bar app that visualises Google Calendar meetings as animated jets. Each meeting becomes a parked jet on a runway dock; when it's time to join, the jet takes flight across the screen. Built entirely in native Swift/SwiftUI with no external dependencies.

**Bundle ID:** `com.stacktreelabs.meetingjets`  
**Minimum macOS:** 13.0  
**Language:** Swift 5.0  
**UI:** SwiftUI + AppKit (NSPanel, NSStatusBar)

---

## Repository Layout

```
MeetingJets/
├── .env                          # Local secrets — git-ignored, never commit
├── .env.example                  # Template for new devs
├── .gitignore
├── MeetingJets.xcodeproj/
└── MeetingJets/
    ├── MeetingJetsApp.swift      # @main, AppDelegate, app lifecycle
    ├── Config.swift              # Loads .env; exposes GoogleConfig
    ├── Models/
    ├── Services/
    ├── Views/
    │   └── Effects/
    ├── Shapes/
    └── Themes/
```

---

## Secrets & Environment

Credentials are **never hardcoded**. `Config.swift` reads a `.env` file from the project root using `#file` at compile time.

```
# .env (git-ignored)
GOOGLE_CLIENT_ID=<your-client-id>.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=<your-client-secret>
```

To set up a new dev environment:
1. Copy `.env.example` to `.env`
2. Fill in credentials from Google Cloud Console (OAuth 2.0 → Desktop app)
3. Build — the app will `assertionFailure` at launch if `.env` is missing

Refresh tokens are stored in Keychain under service `com.stacktreelabs.meetingjets`, key `refreshToken`. Access tokens are kept in memory only.

---

## Architecture

**Pattern:** MVVM-lite with Combine.  
- Services are `ObservableObject` singletons injected via `.environmentObject`  
- Models are plain structs/enums  
- Views are passive — they read state, never mutate it directly  

**Key services and their responsibilities:**

| Service | Role |
|---|---|
| `GoogleAuthService` | OAuth 2.0 flow, token refresh, local callback HTTP server (ports 52000–52100) |
| `GoogleCalendarService` | Event fetching (full + 60s incremental), conflict detection, meeting-link parsing |
| `SchedulerService` | 1-second timer; clusters meetings into `FlightGroup`s, triggers launches |
| `ThemeManager` | Loads active themes; resolves fonts with fallbacks |
| `WindowManager` | Owns all four NSPanels (dock, menu-bar, overlay, tooltip) |
| `AppSettings` | UserDefaults persistence for user preferences |
| `KeychainHelper` | CRUD wrapper around Security framework |
| `LaunchAtLoginManager` | SMAppService integration |

---

## Active Themes

Only two themes are in `ThemeManager.allThemes`. Adding more themes requires adding them to that array.

| Theme | Style |
|---|---|
| `ArcadeTheme` | Green-on-black 80s retro; fighter jet; military radar; scanlines |
| `StickerTheme` | Cream & terracotta; paper airplane; sketch radar; paper texture |

Eleven additional theme files exist in `Themes/` but are not wired up yet.

---

## Jet Shapes (JetShape.swift)

Fighter jet, paper airplane, origami crane, bow, cat, pokeball, cupcake, broomstick, pixel plane, pencil doodle.

Each shape provides a SwiftUI `View` (for dock display) and a `Shape` (for overlay animation). Idle animations: bob, sway, wiggle, wobble, hover, breathe.

---

## Data Flow

```
GoogleCalendarService
  → fetches events every 60 s
  → publishes [Meeting] via @Published

SchedulerService
  → subscribes to [Meeting]
  → clusters into FlightGroups (conflicts within 2-minute window)
  → fires launch N seconds before meeting (user-configurable lead time)
  → tells WindowManager to show overlay

WindowManager
  → animates FlyingJetOverlayView full-screen
  → plays ParticleTrailView + LaunchEffectView
```

---

## Build Notes

- **Sandbox:** enabled. Entitlements grant `network.client` and `network.server` (needed for OAuth callback).
- **Info.plist:** auto-generated (`GENERATE_INFOPLIST_FILE = YES`). Do not create a manual `Info.plist`.
- **No SPM / CocoaPods / Carthage** — all dependencies are native Apple frameworks.
- **Demo mode:** set `AppSettings.useDemoData = true` to skip auth and load synthetic meetings.
- **Launch-at-login:** requires the `.app` to be in `/Applications`. Will silently fail from DerivedData.

---

## Common Tasks

### Add a new theme
1. Create `Themes/MyTheme.swift` conforming to `AppTheme` protocol (see `AppTheme.swift` for required properties)
2. Add an instance to `ThemeManager.allThemes` in `ThemeManager.swift`
3. If the theme needs a custom menu-bar popover, add a case to `MenuBarPopoverView.swift`

### Add a new jet shape
1. Add an enum case to `JetShapeType` in `JetShape.swift`
2. Implement the `view(color:size:)` and `shape` computed properties in the relevant switch statements

### Add a new particle / effect type
- Particles: `ParticleTrailView.swift` — add a case to `ParticleType` and handle it in `particleView()`
- Launch effects: `LaunchEffectView.swift` — add a case to `LaunchEffectType`
- Background effects: `BackgroundEffectView.swift` — add a case to `BackgroundEffectType`

### Refresh calendar data manually
Call `GoogleCalendarService.shared.fetchAllEvents()` — it debounces duplicate calls automatically.

---

## Priority Scoring (FlightGroup)

When meetings overlap within 2 minutes, `FlightGroup.priorityScore()` ranks them:

| Signal | Points |
|---|---|
| Has video link (Meet/Zoom/Teams/etc.) | +50 |
| User is organizer | +30 |
| Attendee count (capped at 10) | 0–30 |
| Duration ≤ 30 min | +20 |
| Recurring event | +5 |

The highest-scoring meeting leads the formation; others follow with a rank badge.

---

## Frameworks Used

All native — no external packages.

`SwiftUI` · `AppKit` · `Combine` · `Foundation` · `Network` · `ServiceManagement` · `Security` · `UserNotifications`
