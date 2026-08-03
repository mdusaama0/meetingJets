# Security Policy

## Reporting a vulnerability

If you discover a security issue, please **do not** open a public GitHub issue with exploit details.

Email the maintainers privately or use [GitHub Security Advisories](https://docs.github.com/en/code-security/security-advisories/working-with-repository-security-advisories/creating-a-repository-security-advisory) if enabled on the repository.

---

## What MeetingJets stores locally

| Data | Where | Notes |
|---|---|---|
| Google OAuth refresh token | macOS Keychain (`com.stacktreelabs.meetingjets`) | Encrypted by the OS; device-only accessibility |
| Google access token | In-memory only | Cleared on sign-out |
| Signed-in email | `UserDefaults` | Display only |
| Calendar events | In-memory cache | Refreshed from Google Calendar API |
| User preferences | `UserDefaults` | Theme, lead time, dock position, etc. |

MeetingJets does **not** run a backend. Calendar data is fetched directly from Google and never sent to a third-party server operated by this project.

---

## OAuth scopes

The app requests only:

- `https://www.googleapis.com/auth/calendar.readonly`
- `https://www.googleapis.com/auth/userinfo.email`

It cannot create, edit, or delete calendar events.

---

## Credentials & open-source setup

### Never commit secrets

These files must stay out of git (already in `.gitignore`):

- `.env`
- `MeetingJets/.env`
- `client_secret_*.json`
- Any exported `.p12` signing certificates

### Each developer needs their own Google OAuth client

When building from source, create your own **Desktop app** OAuth client in [Google Cloud Console](https://console.cloud.google.com/apis/credentials). Do not share production client secrets in issues, PRs, or chat.

### `.env` is bundled into the app at build time

`MeetingJets/.env` is copied into the app bundle as a resource. That means:

- Anyone who receives a **pre-built `.app` or `.dmg`** can extract the embedded client ID and client secret.
- This is normal for desktop OAuth, but you should treat embedded credentials as **public** and restrict them in Google Cloud Console (see below).

---

## Google Cloud Console hardening (recommended)

For the OAuth client you use with MeetingJets:

1. **OAuth consent screen** — keep the app in *Testing* until you are ready for public review; add only trusted test users while in testing mode.
2. **API restrictions** — limit the client to the **Google Calendar API** (and any other APIs you explicitly enable).
3. **Rotate secrets** if a client secret is ever leaked — generate a new secret in Cloud Console and rebuild.
4. Do **not** reuse the same OAuth client for CI release builds and personal development unless you accept that release artifacts embed those credentials.

For public GitHub Actions release builds, store `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` as **repository secrets**, not in the workflow file.

---

## Security measures in the codebase

| Area | Implementation |
|---|---|
| OAuth callback server | Binds to `127.0.0.1` only during sign-in (not all network interfaces) |
| OAuth CSRF protection | `state` parameter generated per sign-in and validated on callback |
| Token storage | Refresh token in Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` |
| App sandbox | Enabled — network client + local server entitlements only |
| Calendar access | Read-only API scope |
| Sign-out | Revokes access token with Google and deletes Keychain entry |

---

## Known limitations

These are accepted trade-offs for a native desktop calendar client, not bugs to fix silently:

1. **Embedded client secret** — Desktop OAuth clients bundle credentials in the app. Use Google Cloud restrictions and rotate if exposed.
2. **No PKCE yet** — The flow uses the standard Google desktop authorization-code exchange with client secret. PKCE could be added in a future version for defense in depth.
3. **Local sign-in window** — OAuth opens in the system browser; users should complete sign-in promptly and only on their own machine.
4. **Unsigned CI builds** — GitHub Actions produces unsigned DMGs. Users must right-click → Open the first time (Gatekeeper).

---

## Pre-release checklist for maintainers

- [ ] Confirm `.env` and `MeetingJets/.env` are not tracked by git
- [ ] Confirm no secrets in `git log` (`git log -p -- .env MeetingJets/.env`)
- [ ] GitHub Actions secrets configured for CI builds only
- [ ] OAuth consent screen and test users configured appropriately
- [ ] Privacy Policy and Terms links in `AboutView.swift` point to live pages before publishing
