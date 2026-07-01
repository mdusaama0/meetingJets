# Contributing to MeetingJets

Thank you for helping improve MeetingJets! This guide covers how to set up a dev environment, make changes, and open a pull request.

---

## Table of contents

- [Before you start](#before-you-start)
- [Development setup](#development-setup)
- [Project conventions](#project-conventions)
- [Making changes](#making-changes)
- [Adding a theme](#adding-a-theme)
- [Adding a jet shape](#adding-a-jet-shape)
- [Adding an effect](#adding-an-effect)
- [Submitting a pull request](#submitting-a-pull-request)
- [Security](#security)
- [Questions](#questions)

---

## Before you start

- **macOS 13+** and **Xcode 15+** are required for the primary app.
- You need your **own Google OAuth Desktop client** — do not commit or share credentials.
- Read [README.md](README.md) for user-facing setup and [SECURITY.md](SECURITY.md) before touching auth or secrets.
- For deeper architecture notes, see [CLAUDE.md](CLAUDE.md).

---

## Development setup

### 1. Fork and clone

```bash
git clone https://github.com/YOUR_USERNAME/meetingJets.git
cd meetingJets
git remote add upstream https://github.com/mdusaama0/meetingJets.git
```

### 2. Configure credentials

```bash
cp .env.example MeetingJets/.env
```

Edit `MeetingJets/.env` with your Google Cloud **Desktop app** OAuth client ID and secret. See [README.md → Setup](README.md#setup-build-from-source) for the full Google Cloud Console walkthrough.

> The file **must** be at `MeetingJets/.env`. Xcode copies it into the app bundle at build time.

### 3. Build and run

```bash
open MeetingJets.xcodeproj
```

Select the **MeetingJets** scheme and press **⌘R**. The app appears in the menu bar.

### 4. Verify from the command line (optional)

```bash
xcodebuild \
  -project MeetingJets.xcodeproj \
  -scheme MeetingJets \
  -configuration Debug \
  -destination "generic/platform=macOS" \
  build
```

---

## Project conventions

MeetingJets is **100% native Swift/SwiftUI** — no SPM, CocoaPods, or Carthage dependencies.

| Area | Convention |
|---|---|
| Architecture | MVVM-lite with Combine; services are `ObservableObject` singletons |
| Views | Passive — read state from services, don't mutate business logic directly |
| Models | Plain structs/enums in `MeetingJets/Models/` |
| Services | Business logic in `MeetingJets/Services/` |
| Themes | One file per theme in `MeetingJets/Themes/`, conforming to `AppTheme` |
| Secrets | Never hardcoded; loaded from `MeetingJets/.env` via `Config.swift` |
| UI strings | Match existing theme tone (Arcade = uppercase mono; Sticker = Marker Felt Wide) |

### Code style

- Match the style of the file you are editing — naming, spacing, and comment density.
- Keep diffs focused. One logical change per PR when possible.
- Avoid drive-by refactors unrelated to your change.
- Prefer extending existing types over duplicating logic.

### What not to commit

| Never commit | Why |
|---|---|
| `MeetingJets/.env` or `.env` | Contains OAuth client secret |
| `client_secret_*.json` | Google credential export |
| `*.p12`, provisioning profiles | Signing material |
| Personal calendar data or screenshots with real meeting titles | Privacy |

Run `git status` before pushing. If you accidentally commit a secret, rotate it in Google Cloud Console immediately and force-push is **not** enough — treat the secret as compromised.

---

## Making changes

### Branch naming

```text
feature/sticker-settings-layout
fix/popover-corner-radius
docs/contributing-guide
```

### Suggested workflow

```bash
git checkout main
git pull upstream main
git checkout -b feature/my-change
# … edit, build, test …
git add -p
git commit -m "Add sticker theme card hover state"
git push origin feature/my-change
```

Open a PR against `main` on GitHub.

### Manual test checklist

Before opening a PR, verify the behaviour you touched:

- [ ] App builds without errors (**⌘R** or `xcodebuild`)
- [ ] Sign-in flow completes (if auth code changed)
- [ ] Calendar events load after sign-in (if calendar code changed)
- [ ] Menu-bar popover opens and closes (if UI/window code changed)
- [ ] Runway dock shows and hides on mouse hover (if `WindowManager` changed)
- [ ] Jet launch animation plays at lead time (if scheduler changed)
- [ ] Both **Arcade** and **Sticker** themes look correct (if UI changed)

There is no automated test suite yet — manual verification on macOS is expected.

---

## Adding a theme

1. Create `MeetingJets/Themes/MyTheme.swift` conforming to `AppTheme` (see `ArcadeTheme.swift` or `StickerTheme.swift`).
2. Register it in `ThemeManager.allThemes` inside `ThemeManager.swift`.
3. If the theme needs a custom popover layout, add a case in `MenuBarPopoverView.swift` (see `.sticker` → `StickerPopoverView`).
4. Test theme picker in Settings and all four panels: dock, popover, overlay, tooltip.

Only themes in `ThemeManager.allThemes` appear in the app. Additional theme files exist in `Themes/` but are not wired up yet.

---

## Adding a jet shape

1. Add a case to `JetShapeType` in `MeetingJets/Shapes/JetShape.swift`.
2. Implement `view(color:size:)` and `shape` in the relevant switch statements.
3. Set `jetShape` on your theme struct.
4. Verify idle animation and overlay fly path.

---

## Adding an effect

| Effect type | File | Enum |
|---|---|---|
| Particle trail | `Views/Effects/ParticleTrailView.swift` | `ParticleType` |
| Launch effect | `Views/Effects/LaunchEffectView.swift` | `LaunchEffectType` |
| Background | `Views/Effects/BackgroundEffectView.swift` | `BackgroundEffectType` |

Add a new enum case and handle it in the view's switch/builder. Reference an existing effect for the pattern.

---

## Submitting a pull request

### PR title

Use a clear, imperative summary:

```text
Add Synthwave theme to theme picker
Fix menu popover corner radius for sticker theme
Remove Launch All button from production popovers
```

### PR description

Include:

1. **What** changed and **why**
2. **How to test** — step-by-step for reviewers
3. **Screenshots or screen recordings** for UI changes (use demo/fake meeting names, not real calendar data)
4. **Breaking changes** if any

### Review expectations

- CI runs **Build macOS** on PRs to `main` (compile check; fork PRs use placeholder OAuth credentials).
- Releases are cut by pushing tags (`v*`) — see [SETUP_CI.md](SETUP_CI.md).
- Maintainers: see [.github/MAINTAINER.md](.github/MAINTAINER.md) for branch protection and labels.
- Keep PRs reasonably sized — large features can be split (e.g. theme + unrelated refactor).

---

## Security

- Report vulnerabilities privately — see [SECURITY.md](SECURITY.md). Do not open public issues with exploit details.
- Do not include OAuth tokens, refresh tokens, or `.env` contents in issues or PRs.
- Auth and Keychain changes receive extra scrutiny — explain the threat model in your PR description.

---

## Questions

- **Bug reports:** [Open a bug report](https://github.com/mdusaama0/meetingJets/issues/new?template=bug_report.yml)
- **Feature ideas:** [Open a feature request](https://github.com/mdusaama0/meetingJets/issues/new?template=feature_request.yml)
- **Questions:** [GitHub Discussions](https://github.com/mdusaama0/meetingJets/discussions)
- **Architecture:** [CLAUDE.md](CLAUDE.md)
- **Maintainers:** [.github/MAINTAINER.md](.github/MAINTAINER.md)

---

## Code of Conduct

This project follows the [Contributor Covenant](CODE_OF_CONDUCT.md). By participating, you agree to uphold it.

## License

By contributing, you agree that your contributions will be licensed under the [MIT License](LICENSE).
