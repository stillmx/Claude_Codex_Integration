# GitHub Publishing Guide — Claude_Codex_Integration

This guide explains how to publish Claude_Codex_Integration to GitHub.

## Recommended repository name

```text
Claude_Codex_Integration
```

## Recommended description

```text
AI development workflow where Claude builds, Codex audits, and Still configures each project for Assisted Handoff.
```

## Before publishing

Review these decisions:

1. Repository visibility: public or private.
2. License: no license yet / MIT / Apache-2.0 / proprietary.
3. GitHub username or organization.
4. Final README and credits.

## Option A — Upload using GitHub website

1. Go to GitHub.
2. Click **New repository**.
3. Repository name: `Claude_Codex_Integration`.
4. Choose public or private.
5. Do not add a README if this folder already contains one.
6. Create the repository.
7. Upload the files from the `Claude_Codex_Integration` folder.
8. Commit the upload.

This is the easiest option if you do not want to use terminal.

## Option B — Upload using Git command line

Open a terminal inside the `Claude_Codex_Integration` folder and run:

```bash
git init
git add .
git commit -m "Initial release: Claude_Codex_Integration"
git branch -M main
git remote add origin https://github.com/YOUR_USER/Claude_Codex_Integration.git
git push -u origin main
```

Replace `YOUR_USER` with your GitHub username.

Example:

```bash
git remote add origin https://github.com/stillmx/Claude_Codex_Integration.git
```

## Option C — GitHub Desktop

1. Install GitHub Desktop.
2. Add the local folder `Claude_Codex_Integration`.
3. Publish repository.
4. Choose repository name and visibility.
5. Push.

## Publishing a release

The release tag is **derived from `VERSION`**, never typed from memory.

Rules:

- The tag is `v` + the content of `VERSION`. Example: `VERSION` = `2.9.2-beta` gives the
  tag `v2.9.2-beta`.
- `VERSION` and `manifest.json` -> `version` must be identical before tagging. If they
  differ, fix that first; it is a release defect.
- Create the tag **only after** the final commit of the phase **and** a Codex audit that
  returns `PASS`.
- **Never reuse or move a published tag.** If the tag already exists, raise the version
  instead. Two different contents must never share one version.
- See [UPDATE.md](../UPDATE.md) for the full version contract.

Check the version and whether the tag already exists:

```bash
cat VERSION
grep -n '"version"' manifest.json
git tag -l
```

Windows:

```powershell
$version = (Get-Content VERSION -Raw).Trim()
$manifest = (Get-Content manifest.json -Raw | ConvertFrom-Json).version
if ($version -ne $manifest) { throw "VERSION and manifest.json disagree: $version vs $manifest" }
if (git tag -l "v$version") { throw "Tag v$version already exists. Raise the version." }
git tag -a "v$version" -m "Claude_Codex_Integration v$version"
```

macOS/Linux:

```bash
version="$(tr -d '\r\n' < VERSION)"
git rev-parse "v$version" >/dev/null 2>&1 && { echo "Tag v$version already exists. Raise the version."; exit 1; }
git tag -a "v$version" -m "Claude_Codex_Integration v$version"
```

Then, on GitHub:

1. Go to **Releases**.
2. Click **Draft a new release**.
3. Tag: the `v<VERSION>` value computed above.
4. Title: `Claude_Codex_Integration v<VERSION>`.
5. Attach the package archive if you publish one, together with its SHA-256 checksum.
6. Publish the release.

Users who watch **Releases** on the repository are notified. Still never checks for
updates by itself.

## Installation prompt for users

Once uploaded, users can install globally by opening Claude/Codex in the downloaded/cloned folder and saying:

```text
Instala Claude_Codex_Integration / Still globalmente desde esta carpeta. No uses Python.
```

Then, in each project:

```text
Still, configura este proyecto para Claude+Codex_Integration.
```
