# CI/CD Setup Guide

The GitHub Actions workflow builds a macOS `.dmg` and a Windows `.msi`/`.exe` installer on every push. On version tags (`v*`) it creates a GitHub Release with all installers attached.

---

## Step 1 — Add GitHub Secrets

Go to your repo on GitHub:  
**Settings → Secrets and variables → Actions → New repository secret**

Add these two secrets:

| Secret name | Value | Where to find it |
|---|---|---|
| `GOOGLE_CLIENT_ID` | Your OAuth client ID | `.env` file or the credentials JSON |
| `GOOGLE_CLIENT_SECRET` | Your OAuth client secret | `.env` file or the credentials JSON |

These are injected at build time — they are **never stored in the repository**.

---

## Step 2 — Verify the workflow triggers

Push anything to `main`:

```bash
git push origin main
```

Go to **Actions** tab in your GitHub repo and watch both jobs run in parallel.

- **Build macOS DMG** — runs on `macos-14` (Apple Silicon)
- **Build Windows Installer** — runs on `windows-latest`

Download the built installers from the **Artifacts** section at the bottom of the run summary.

---

## Step 3 — Create a release

Tag a commit with a `v` prefix to trigger the full release pipeline:

```bash
git tag v1.0.0
git push origin v1.0.0
```

Both jobs build → the **Finalize Release** job collects all artifacts → a GitHub Release is created with:
- `MeetingJets-1.0.0-macOS.dmg`
- `MeetingJets_1.0.0_x64_en-US.msi`
- `MeetingJets_1.0.0_x64-setup.exe`

---

## Step 4 (Optional) — Apple code signing & notarization

The macOS build is currently **unsigned**. Users will see a Gatekeeper warning ("unidentified developer") and must right-click → Open. When you have an Apple Developer account:

1. Export a `.p12` Developer ID certificate from Keychain Access
2. Add these additional secrets:

| Secret name | Value |
|---|---|
| `APPLE_CERTIFICATE` | Base64-encoded `.p12` — `base64 -i cert.p12` |
| `APPLE_CERTIFICATE_PASSWORD` | Password used when exporting the `.p12` |
| `APPLE_ID` | Your Apple ID email |
| `APPLE_APP_PASSWORD` | App-specific password from [appleid.apple.com](https://appleid.apple.com) |
| `APPLE_TEAM_ID` | 10-character team ID from developer.apple.com |

3. In `.github/workflows/build.yml`, find the comment that says `# TODO: When an Apple Developer account is available` and replace the unsigned build flags with:

```yaml
- name: Import signing certificate
  env:
    APPLE_CERTIFICATE: ${{ secrets.APPLE_CERTIFICATE }}
    APPLE_CERTIFICATE_PASSWORD: ${{ secrets.APPLE_CERTIFICATE_PASSWORD }}
  run: |
    echo "$APPLE_CERTIFICATE" | base64 --decode > cert.p12
    security create-keychain -p "" ci.keychain
    security import cert.p12 -k ci.keychain -P "$APPLE_CERTIFICATE_PASSWORD" -T /usr/bin/codesign
    security list-keychains -s ci.keychain
    security set-keychain-settings ci.keychain
    security unlock-keychain -p "" ci.keychain

- name: Build signed archive
  run: |
    xcodebuild \
      -project MeetingJets.xcodeproj \
      -scheme MeetingJets \
      -configuration Release \
      -archivePath build/MeetingJets.xcarchive \
      -destination "generic/platform=macOS" \
      ARCHS="x86_64 arm64" \
      ONLY_ACTIVE_ARCH=NO \
      DEVELOPMENT_TEAM=${{ secrets.APPLE_TEAM_ID }} \
      archive

- name: Notarize DMG
  env:
    APPLE_ID: ${{ secrets.APPLE_ID }}
    APPLE_APP_PASSWORD: ${{ secrets.APPLE_APP_PASSWORD }}
    APPLE_TEAM_ID: ${{ secrets.APPLE_TEAM_ID }}
  run: |
    xcrun notarytool submit "build/$DMG_NAME" \
      --apple-id "$APPLE_ID" \
      --password "$APPLE_APP_PASSWORD" \
      --team-id "$APPLE_TEAM_ID" \
      --wait
    xcrun stapler staple "build/$DMG_NAME"
```

---

## Local developer setup (Windows)

`config.rs` in the Windows project contains placeholder credentials. To build locally:

```bash
cp meetingjets-windows/src-tauri/src/config.rs.example \
   meetingjets-windows/src-tauri/src/config.rs
# Edit config.rs and fill in CLIENT_ID and CLIENT_SECRET
cd meetingjets-windows && npm install && npm run tauri dev
```

---

## Trigger a build manually

In the **Actions** tab, select **Build & Release MeetingJets** → **Run workflow** → choose the branch → click the green button. Useful for testing CI changes without pushing code.
