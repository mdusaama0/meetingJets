# MeetingJets ✈️

![CI](https://github.com/mdusaama0/meetingJets/actions/workflows/ci.yml/badge.svg)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Contributing](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

A native macOS menu-bar app that turns your Google Calendar meetings into animated jets. When it's time to join a call, your jet takes off across the screen — with particle trails, formation flights for overlapping meetings, and customisable visual themes.

> **Platform:** macOS 13+ (Swift/SwiftUI). An experimental Windows port lives in [`meetingjets-windows/`](meetingjets-windows/) but the primary app is macOS.

---

## Features

- **Runway dock** — upcoming meetings appear as parked jets on any screen edge
- **Launch animations** — full-screen flyovers at a configurable lead time before each meeting
- **Formation flights** — overlapping meetings launch together with priority ranking
- **Google Calendar sync** — read-only OAuth; events refresh every 60 seconds
- **Auto-join** — optionally open the meeting link on time or 30 seconds late
- **Themes** — Arcade (retro green/black) and Sticker (cream/terracotta); more in `Themes/`
- **Privacy-first** — no backend; calendar data stays on your Mac

---

## Requirements

| Requirement | Details |
|---|---|
| macOS | 13.0 (Ventura) or later |
| Xcode | 15 or later (to build from source) |
| Google account | With Google Calendar enabled |
| Google Cloud project | OAuth Desktop client (free — setup below) |

---

## Setup (build from source)

### 1. Clone the repository

```bash
git clone https://github.com/mdusaama0/meetingJets.git
cd meetingJets
```

### 2. Create Google OAuth credentials

You need your **own** OAuth client. Do not use someone else's client secret.

1. Open [Google Cloud Console](https://console.cloud.google.com/)
2. Create a project (or select an existing one)
3. **Enable the API**
   - Go to **APIs & Services → Library**
   - Search for **Google Calendar API** → **Enable**
4. **Configure OAuth consent screen**
   - Go to **APIs & Services → OAuth consent screen**
   - Choose **External** (or Internal if using Google Workspace)
   - Fill in app name, support email, and developer contact
   - Add scopes:
     - `.../auth/calendar.readonly`
     - `.../auth/userinfo.email`
   - While in **Testing** mode, add your Google account under **Test users**
5. **Create credentials**
   - Go to **APIs & Services → Credentials → Create credentials → OAuth client ID**
   - Application type: **Desktop app**
   - Copy the **Client ID** and **Client secret**

> **Redirect URI:** Desktop/installed apps use `http://127.0.0.1:<port>/` dynamically during sign-in. You do **not** need to register individual localhost ports in Google Cloud Console.

### 3. Add your credentials to the project

```bash
cp .env.example MeetingJets/.env
```

Edit `MeetingJets/.env`:

```env
GOOGLE_CLIENT_ID=123456789.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=GOCSPX-your-secret-here
```

**Important:** The file must live at `MeetingJets/.env` (inside the app source folder). Xcode copies it into the app bundle at build time. This file is git-ignored — never commit it.

### 4. Build and run in Xcode

```bash
open MeetingJets.xcodeproj
```

1. Select the **MeetingJets** scheme
2. Press **⌘R** to build and run
3. The app appears in the menu bar (airplane icon)

If the app crashes on launch with an assertion about a missing `.env`, confirm that `MeetingJets/.env` exists and is listed under **Copy Bundle Resources** in the Xcode target (it should be by default).

### 5. First launch

1. Click the menu-bar icon
2. **Sign in with Google** — your browser opens for OAuth; return to the app when done
3. Open **Settings → Calendars** and choose which calendars to show
4. Adjust **Launch Timing**, **Dock Position**, and **Theme** as you like

---

## Usage

| Action | How |
|---|---|
| View upcoming meetings | Open the menu-bar popover or hover the runway dock |
| Join a meeting early | Click a meeting row or dock jet (opens the video link) |
| Preview animation | Click a dock jet that has no link |
| Change lead time | Settings → Launch Timing → Notify before meeting |
| Auto-open links | Settings → Launch Timing → Auto-join meetings |
| Quit | Power button in the popover header, or **⌘Q** |

Completed and past meetings move to the **bottom** of the meeting list automatically.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| App crashes on launch | Create `MeetingJets/.env` with valid credentials (see step 3) |
| "Access blocked" during sign-in | Add your Google account as a **Test user** on the OAuth consent screen, or publish the consent screen |
| No meetings appear | Settings → Calendars — enable the calendars you want |
| Sign-in times out | Complete the browser flow within 5 minutes; try again |
| Launch at login doesn't work | Install the app in `/Applications` (won't work from DerivedData) |
| Gatekeeper blocks the app (release DMG) | Right-click the app → **Open** the first time |

---

## Project structure

```
MeetingJets/
├── .env.example              # Template — copy to MeetingJets/.env
├── LICENSE                   # MIT
├── SECURITY.md               # Security policy & open-source guidance
├── MeetingJets.xcodeproj/
└── MeetingJets/
    ├── Config.swift          # Loads .env from app bundle
    ├── MeetingJetsApp.swift  # App entry point
    ├── Models/               # Meeting, FlightGroup, themes…
    ├── Services/             # Auth, calendar sync, scheduler, windows
    ├── Views/                # SwiftUI UI + effects
    ├── Shapes/               # Jet shapes & idle animations
    └── Themes/               # Visual themes
```

### Key services

| File | Role |
|---|---|
| `GoogleAuthService.swift` | OAuth 2.0 + local callback on `127.0.0.1:52000–52100` |
| `GoogleCalendarService.swift` | Event fetch, sync, meeting-link parsing |
| `SchedulerService.swift` | 1-second timer; launch timing & auto-join |
| `WindowManager.swift` | Dock, menu-bar popover, overlay, tooltip panels |
| `KeychainHelper.swift` | Secure refresh-token storage |

---

## Security

MeetingJets is designed to keep credentials and calendar data on your machine. See **[SECURITY.md](SECURITY.md)** for the full policy, vulnerability reporting, and maintainer checklist.

Summary:

- **No hardcoded secrets** — credentials live in `MeetingJets/.env` (git-ignored)
- **Read-only calendar scope** — cannot modify your calendar
- **Keychain storage** — refresh tokens encrypted by macOS
- **Sandboxed** — App Sandbox with network client/server only
- **Local OAuth callback** — binds to `127.0.0.1` with CSRF `state` validation

**Before you open-source or fork:** use your own Google OAuth client, never commit `.env`, and read [SECURITY.md](SECURITY.md).

---

## Contributing

Pull requests are welcome! Please read **[CONTRIBUTING.md](CONTRIBUTING.md)** for setup, conventions, and the PR checklist.

Quick start:

1. Fork the repo
2. `cp .env.example MeetingJets/.env` and add your Google OAuth credentials
3. Create a branch (`git checkout -b feature/my-theme`)
4. Build with **⌘R** in Xcode
5. Open a pull request

Do not include credentials, `.env` files, or personal calendar data in PRs.

---

## CI / Releases

| Workflow | Trigger | Purpose |
|---|---|---|
| [CI](.github/workflows/ci.yml) | PRs and pushes to `main` | Compile check (placeholder OAuth on fork PRs) |
| [Release](.github/workflows/release.yml) | Tags `v*` | Build DMG and publish GitHub Release |

Maintainers: configure repository secrets and branch protection using **[.github/MAINTAINER.md](.github/MAINTAINER.md)**.

Release builds require these **repository secrets**:

| Secret | Purpose |
|---|---|
| `GOOGLE_CLIENT_ID` | Embedded in release app bundle |
| `GOOGLE_CLIENT_SECRET` | Embedded in release app bundle |

See [SETUP_CI.md](SETUP_CI.md) for details. Use a dedicated OAuth client for CI releases, not your personal dev credentials.

```bash
git tag v1.0.0
git push origin v1.0.0
```

---

## License

MIT — see [LICENSE](LICENSE).
