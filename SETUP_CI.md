# CI/CD Setup Guide

MeetingJets uses two GitHub Actions workflows:

| Workflow | File | Trigger |
|---|---|---|
| **CI** | `.github/workflows/ci.yml` | Pull requests and pushes to `main` |
| **Release** | `.github/workflows/release.yml` | Version tags (`v*`) |

For repository settings (branch protection, labels, Discussions), see **[.github/MAINTAINER.md](.github/MAINTAINER.md)**.

---

## Step 1 — Add GitHub Secrets (releases only)

Go to your repo on GitHub:  
**Settings → Secrets and variables → Actions → New repository secret**

Add these two secrets:

| Secret name | Value | Where to find it |
|---|---|---|
| `GOOGLE_CLIENT_ID` | Your OAuth client ID | `MeetingJets/.env` or Google Cloud Console |
| `GOOGLE_CLIENT_SECRET` | Your OAuth client secret | Same |

These are injected at **release** build time only — they are **never stored in the repository**.

**Recommendations:**

- Use a **dedicated OAuth Desktop client** for CI releases
- Restrict it in Google Cloud Console (Calendar API only)
- Rotate if a release DMG is leaked — credentials are embedded in the app bundle

**Pull requests:** Fork PRs do not receive secrets. CI uses placeholder credentials and only verifies the project compiles.

---

## Step 2 — Verify CI on pull requests

Open a PR to `main`. The **Build macOS** job should pass without secrets.

Push to `main` uses real secrets if configured (compile check with your OAuth client embedded).

---

## Step 3 — Create a release

Tag a commit with a `v` prefix:

```bash
git tag v1.0.0
git push origin v1.0.0
```

The **Release** workflow builds an unsigned `.dmg` and attaches it to a GitHub Release.

> **macOS Gatekeeper:** Users must right-click → Open the first time (unsigned build).

---

## Step 4 (Optional) — Apple code signing & notarization

The macOS build is currently **unsigned**. When you have an Apple Developer account, add signing steps to `.github/workflows/release.yml`:

| Secret name | Value |
|---|---|
| `APPLE_CERTIFICATE` | Base64-encoded `.p12` — `base64 -i cert.p12` |
| `APPLE_CERTIFICATE_PASSWORD` | Password used when exporting the `.p12` |
| `APPLE_ID` | Your Apple ID email |
| `APPLE_APP_PASSWORD` | App-specific password from [appleid.apple.com](https://appleid.apple.com) |
| `APPLE_TEAM_ID` | 10-character team ID from developer.apple.com |

See Apple's [notarization docs](https://developer.apple.com/documentation/security/notarizing_macos_software_before_distribution) for the full pipeline.

---

## Trigger CI manually

In the **Actions** tab, select **CI** → **Run workflow** → choose branch → **Run workflow**.

---

## Local developer setup

See [README.md](README.md#setup-build-from-source) and [CONTRIBUTING.md](CONTRIBUTING.md).

```bash
cp .env.example MeetingJets/.env
# Edit MeetingJets/.env with your OAuth credentials
open MeetingJets.xcodeproj
```

Windows experimental port: see [meetingjets-windows/README.md](meetingjets-windows/README.md).
