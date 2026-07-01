# Maintainer checklist

One-time GitHub repository settings for open-source best practices.
These cannot be committed as files — configure them in the GitHub UI.

---

## Repository settings

**Settings → General**

- [ ] Set repository visibility to **Public**
- [ ] Add description and website (if any)
- [ ] Enable **Issues**
- [ ] Enable **Discussions** (recommended for Q&A)
- [ ] Disable **Wiki** unless you plan to maintain it
- [ ] Set **Default branch** to `main`

**Settings → General → Pull Requests**

- [ ] Enable **Allow squash merging** (recommended default)
- [ ] Disable **Allow merge commits** (optional — keeps history linear)
- [ ] Enable **Automatically delete head branches**

---

## Labels (Settings → Issues → Labels)

Create these labels for triage:

| Label | Color | Purpose |
|---|---|---|
| `bug` | `#d73a4a` | Something broken |
| `enhancement` | `#a2eeef` | New feature |
| `documentation` | `#0075ca` | Docs only |
| `good first issue` | `#7057ff` | Beginner-friendly |
| `help wanted` | `#008672` | Extra contributor welcome |
| `triage` | `#fbca04` | Needs review |
| `dependencies` | `#0366d6` | Dependabot / CI updates |
| `ci` | `#1d76db` | GitHub Actions |
| `macos` | `#5319e7` | macOS app |
| `wontfix` | `#ffffff` | Declined |

Issue templates already apply `bug`, `enhancement`, and `triage` automatically.

---

## Branch protection (Settings → Branches → Add rule)

Protect `main`:

- [ ] **Require a pull request before merging**
- [ ] **Require approvals**: 1 (or 0 if solo maintainer — still require PR + CI)
- [ ] **Require status checks to pass** → select **`Build macOS`**
- [ ] **Require branches to be up to date before merging**
- [ ] **Do not allow bypassing the above settings**
- [ ] **Restrict who can push to matching branches** → maintainers only

---

## Secrets (Settings → Secrets and variables → Actions)

| Secret | Used for |
|---|---|
| `GOOGLE_CLIENT_ID` | Release builds & main-branch DMG only |
| `GOOGLE_CLIENT_SECRET` | Release builds & main-branch DMG only |

Use a **dedicated OAuth client** for CI — not your personal dev credentials.
Fork PRs never receive secrets; CI uses placeholder credentials to compile only.

---

## Security

**Settings → Code security and analysis**

- [ ] Enable **Private vulnerability reporting** (recommended)
- [ ] Enable **Dependabot alerts** (if available for your plan)
- [ ] Enable **Dependabot security updates**

`.github/dependabot.yml` already opens weekly PRs for GitHub Actions updates.

---

## Releases

Tag releases as `v1.0.0`, `v1.1.0`, etc. Pushing a tag triggers `.github/workflows/release.yml`, which builds a DMG and attaches it to a GitHub Release.

```bash
git tag v1.0.0
git push origin v1.0.0
```

---

## Community profile

GitHub shows a **Community Standards** checklist on the repo homepage. After merging these files, you should have:

- README
- LICENSE
- CONTRIBUTING
- CODE_OF_CONDUCT
- SECURITY
- Issue templates
- Pull request template

Optional: add a **Release** with a DMG so the README download section is meaningful.
