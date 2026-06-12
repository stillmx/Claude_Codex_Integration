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
git commit -m "Initial release: Claude_Codex_Integration v2.9"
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

## Recommended first release

After pushing to GitHub:

1. Go to **Releases**.
2. Click **Draft a new release**.
3. Tag: `v2.9.0`.
4. Title: `Claude_Codex_Integration v2.9.0`.
5. Attach the ZIP if desired.
6. Publish release.

## Installation prompt for users

Once uploaded, users can install globally by opening Claude/Codex in the downloaded/cloned folder and saying:

```text
Instala Claude_Codex_Integration / Still globalmente desde esta carpeta. No uses Python.
```

Then, in each project:

```text
Still, configura este proyecto para Claude+Codex_Integration.
```
