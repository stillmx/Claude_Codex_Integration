# Updating Claude_Codex_Integration / Still

This document defines the **version and update contract** of Claude_Codex_Integration.

It is intentionally conservative:

```text
Still never updates itself.
Still never downloads or executes remote code on its own.
The user decides when, what, and where to update.
```

This phase (`UPDATE_CONTRACT_R1`) fixes the version contract and documents the safe update
model. It **does not ship an updater**. `update-global.ps1`, `update-project.ps1` and any
update-check command do not exist yet and are planned for the future `UPDATE_SYSTEM_R1` phase.

---

## 1. Version contract

### Canonical version of the package

The canonical version of the package comes from exactly two files, which must always match:

| Source | Meaning |
| --- | --- |
| `VERSION` | Plain text, one line, no `v` prefix. Example: `2.9.2-beta` |
| `manifest.json` -> `version` | Same string as `VERSION` |

Rules:

- `VERSION` and `manifest.json#version` **must be identical**. A mismatch is a release defect.
- Versions follow semantic versioning, including pre-release identifiers (`-beta`).
  Comparison must be **semver-aware**, not string-aware: `3.0.0-beta` is *older* than `3.0.0`,
  and `2.10.0` is *newer* than `2.9.9`.
- Any component that needs the package version must read it from `VERSION` (preferred) or
  from `manifest.json#version`. **No script may hardcode a version number.**
- If a version cannot be read, the correct output is `unknown`. Never a guessed or fixed value.

### Version and release tags

The release tag format is `v<version>`: the version `2.9.2-beta` is published as the tag
`v2.9.2-beta`. The contract is `tag == "v" + VERSION`, and it applies **at publication time**:

- A tag is created **only after** the final commit of a phase **and** a Codex audit that
  returns `PASS`. Before that moment the version in `VERSION` is simply the version being
  prepared, and no tag for it exists yet.
- **A published tag is never reused or moved.** If a tag already exists in the repository,
  the next change must raise the version instead of reusing it, otherwise two different
  contents would be identified as the same version.
- Consequently, the version currently in `VERSION` may legitimately have no tag yet. That is
  the normal state during development. It is *not* a defect. The defect is the opposite:
  publishing a tag whose content does not match `VERSION`.

Current state, at the time of writing: `v2.9.0-beta` and `v2.9.1-beta` are published and point
at earlier commits. The version being prepared in this branch is `2.9.2-beta`, and the tag
`v2.9.2-beta` **does not exist yet** and must be created only after the final commit of this
phase and a `PASS` audit. See [docs/GITHUB_PUBLISHING_GUIDE.md](docs/GITHUB_PUBLISHING_GUIDE.md).

### Version numbers inside documentation

Documentation headings such as `Still v2.9` refer to the **minor line**, not to the exact patch
or pre-release version. They are descriptive, not canonical. Do not use them to decide whether
an update is available; use `VERSION` / `manifest.json#version`.

### `manifest.json` update metadata

`manifest.json` also carries a machine-readable `update_contract` block:

```json
"update_contract": {
  "canonical_version_sources": ["VERSION", "manifest.json#version"],
  "release_tag_format": "v<version>",
  "release_tag_created_after_final_commit_and_audit_pass": true,
  "release_tags_are_never_reused": true,
  "project_installation_marker": ".still/INSTALLATION.json",
  "marker_schema_version": 1,
  "auto_update": false,
  "remote_code_execution": false,
  "requires_human_confirmation": true,
  "checksum_policy": {
    "automated_updater": "required",
    "on_missing_or_invalid_checksum": "block",
    "manual_local_install": "out_of_scope_verify_manually"
  },
  "docs": "UPDATE.md"
}
```

---

## 2. Two different installations, two different updates

Still has two independent installation states. They are updated separately and must never be
confused.

| | Global installation | Project installation |
| --- | --- | --- |
| What it is | Makes `Still` recognizable on the machine | Installs the Claude+Codex protocol into one project |
| Where it lives | `~/.still/Claude_Codex_Integration`, `~/.claude/skills/still`, `~/.agents/skills/still`, `~/.codex/skills/still`, plus a marked block in `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` | `CLAUDE.md`, `AGENTS.md`, `.still/`, `.claude/`, `.agents/`, `.codex/`, `scripts/`, `prompts/`, `docs/still/` inside the project |
| Installed by | `install-global.ps1` / `install-global.sh` | `install-project.ps1` / `install-project.sh` |
| Version shown by | `verify-global.ps1` / `verify-global.sh` | `scripts/check-still.ps1` / `scripts/check-still.sh` |
| Version source | `~/.still/Claude_Codex_Integration/VERSION` | `.still/INSTALLATION.json` -> `installed_version` |

**Updating the global installation does not update any project.** Projects keep the version
that was installed into them until they are updated explicitly, one by one.

---

## 3. How users learn about a new version

There is no telemetry, no background check, and no update ping. Discovery is manual and opt-in:

1. **Watch releases on GitHub (recommended).**
   Open <https://github.com/stillmx/Claude_Codex_Integration>, choose **Watch -> Custom ->
   Releases**. GitHub notifies you when a new release is published.
2. **Check the releases page manually.**
   <https://github.com/stillmx/Claude_Codex_Integration/releases>
3. **Compare versions yourself.**

Local version of the global installation:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.still\Claude_Codex_Integration\verify-global.ps1"
```

```bash
bash ~/.still/Claude_Codex_Integration/verify-global.sh
```

Local version of a project installation, from the project root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-still.ps1
```

```bash
bash scripts/check-still.sh
```

Then compare the reported version against the latest release tag on GitHub, remembering that
the tag is `v` + version and that comparison is semver-aware.

Both `check-still` scripts read the marker with a **real JSON parser** (`ConvertFrom-Json` on
Windows; `python3`, `node` or `jq` on macOS/Linux). They never accept a version obtained by
text matching. If the marker is missing, unreadable, invalid JSON, has no `installed_version`,
or that field is not a string, is empty, or contains only whitespace, they print
`Version: unknown` together with the reason. The same applies when no JSON parser is
available. A valid value surrounded by whitespace is reported trimmed, and every parser
branch produces the same answer for the same marker. A
project that reports `unknown` was either installed before the marker existed, or its marker
cannot be trusted. Both cases are expected and are never resolved by guessing.

---

## 4. Per-project installation marker: `.still/INSTALLATION.json`

`.still/INSTALLATION.json` is the **canonical record of what Still installed into a project**.
It is written by `install-project.ps1` / `install-project.sh` and read by `check-still` and by
any future updater.

A full example lives in [docs/examples/INSTALLATION.example.json](docs/examples/INSTALLATION.example.json).

### Fields (marker schema version 1)

| Field | Type | Meaning |
| --- | --- | --- |
| `marker_schema_version` | number | Schema version of this marker. `1` today. A future updater must refuse markers it does not understand instead of guessing |
| `installed_version` | string | Package version installed into this project. Canonical answer to "which Still does this project run?" |
| `installed_at` | string (ISO 8601) | When the installation or last update ran |
| `source_repo` | string | Repository the package came from, taken from `manifest.json#repository`; `unknown` if it could not be determined |
| `source_tag` | string | Release tag the package came from. `unknown` when the package was installed from a folder, because a folder copy carries no tag. A future updater that installs from a verified release asset must fill this in |
| `installer_version` | string | Version of the installer that wrote this marker. Normally equal to `installed_version` |
| `installer` | string | Which installer wrote the marker (`install-project.ps1` or `install-project.sh`) |
| `managed_files` | array of strings | **Static** files Still owns completely. A future updater may replace them, subject to conflict detection |
| `managed_blocks` | array of objects | Blocks Still owns **inside files owned by the user**. Each entry has `file`, `start_marker` and `end_marker`. Only the content between the markers may be replaced; the rest of the file belongs to the user |
| `live_state_files` | array of strings | **Live handoff state** written by Claude, Codex or the user during normal work (`.still/AUDIT_QUEUE.md`, `.still/STATUS.md`, `.still/LAST_RESULT.md`, the Codex reports, and so on). A future updater **must preserve these** and must never restore them from the template |
| `user_modified_files` | array of strings | Managed files the user has intentionally customized. A future updater must not overwrite them without explicit confirmation. Empty at install time; maintained by the user until an updater exists |
| `managed_file_hashes` | object or `null` | Reserved. `null` in schema version 1. `UPDATE_SYSTEM_R1` must compute SHA-256 for the entries of `managed_files` **only**, never for `live_state_files`, and may raise `marker_schema_version` when it starts storing them |
| `last_check_at` | string or `null` | When an update check was last run. `null` means never |
| `last_update_check_result` | string | Result of the last check: `never_checked`, `up_to_date`, `update_available`, or `check_failed` |

### Rules

- The three file categories are disjoint and exhaustive for everything Still installs:
  `managed_files` (static, replaceable), `managed_blocks` (partial ownership inside user
  files), `live_state_files` (never replaced from the template).
- The classification rule used by the installers is: everything under `.still/` except
  `.still/README.md` is live state; `CLAUDE.md` and `AGENTS.md` are block-managed; everything
  else in the template is a static managed file.
- The marker describes files and versions only. It **must never contain credentials, tokens,
  or secrets**.
- The installers build this file with a real JSON serializer (`ConvertTo-Json` on Windows), or
  with an escaping helper plus validation by a real JSON parser (`python3`, `node` or `jq` on
  macOS/Linux). Control characters are encoded as JSON escapes, never deleted.
- **A marker is installed only when a real parser confirmed it is valid.** If the generated
  JSON does not validate, *or* if no parser is available to validate it, the marker is **not**
  written, the temporary file is removed, and the installer prints a warning. Installing the
  template still succeeds; the project simply has no marker and `check-still` reports
  `Version: unknown`. An unvalidated marker is never installed.
- If the marker is missing or unreadable, tools must report `unknown` and keep working.
  Projects installed with older versions of Still stay fully supported.

---

## 5. Updating today (manual, supervised)

### 5.1 Global installation

Re-running the global installer is the supported way to move the global installation forward:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File install-global.ps1
```

```bash
bash install-global.sh
```

`install-global` backs up the Still-owned global paths it replaces (`*.backup.<timestamp>`)
unless `--no-backup` / `-NoBackup` is passed, and it replaces only the block delimited by
`STILL_GLOBAL_INSTRUCTIONS_START` / `_END` inside `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`.

After a global update, close and reopen Claude Code and Codex so they reload the instructions.

### 5.2 Project installation

> **`install-project.ps1` is an installer, not an updater. Do not treat it as one.**

`install-project` works on whole directories. It copies `project_template/` over the project
and overwrites same-named files, including the live state in `.still/` and any local changes in
`.claude/settings.json`, hooks and `scripts/`. It takes timestamped backups, but it does not
diff, does not detect conflicts, does not ask before replacing a customized file, and cannot
roll back on its own. Running it on a live project to "update" it will discard in-flight audit
state and local customizations.

Until `update-project.ps1` exists, update a project like this:

1. **Commit or stash everything first.** A clean `git status` is the real safety net.
2. Read the [CHANGELOG](CHANGELOG.md) for the target version and decide what you actually need.
3. Copy the changed managed files by hand, or run `install-project` **into a scratch folder**
   and diff that folder against your project. Never copy back anything listed in
   `live_state_files`.
4. Re-apply your customizations, especially in `.claude/settings.json` and `scripts/`.
5. Update `.still/INSTALLATION.json` -> `installed_version`, `installed_at`, and record any
   file you customized in `user_modified_files`.
6. Verify: `scripts/check-still.ps1` (or `.sh`) must print `READY` and the new version.
7. Ask Codex to audit the project: `Revisa este proyecto.`

---

## 6. Release assets and checksums

This is a single policy. It applies to the future automated updater and it has no
"confirm and continue anyway" path.

**Automated updater (`UPDATE_SYSTEM_R1`, not implemented yet):**

- Every release must publish a **verifiable asset** (a versioned archive of the package), not
  only the source tarball generated by the platform.
- Every asset must publish a **SHA-256 checksum**.
- The updater **must verify the checksum before installing anything**.
- If the checksum is missing, unreadable, or does not match, the updater **blocks**. It does
  not offer to continue, and no user confirmation can override this. Blocking is the whole
  point of the check.
- The updater must **never execute remote code**. Checking a version is a read of metadata,
  not an execution.
- Failure to reach the network or GitHub must **fail safe**: report "could not check", change
  nothing, and exit without escalating.

**Manual installation (today's supported path):**

- Installing from a local checkout, or from a ZIP the user downloaded and extracted, is
  **outside the automated updater** and outside this checksum rule, because the user chose and
  obtained the artifact themselves.
- When a release publishes a checksum, users are nevertheless advised to verify it manually
  before running any installer:

```powershell
Get-FileHash -Algorithm SHA256 .\Claude_Codex_Integration.zip
```

```bash
shasum -a 256 Claude_Codex_Integration.zip
```

---

## 7. Requirements for a future `update-project.ps1`

### 7.1 Blocking requirement: path confinement

Every path an updater touches comes from `.still/INSTALLATION.json` or from a downloaded
package. Both are inputs, so both are untrusted. Before any read or write, the updater
**must**:

- **Reject absolute paths.** Every entry in `managed_files`, `managed_blocks`,
  `live_state_files` and `user_modified_files` must be a relative path. Anything starting
  with `/`, `\`, a drive letter (`C:`), or a UNC prefix (`\\server\share`) is refused.
- **Reject parent traversal.** Any path containing a `..` component is refused, before and
  after normalization.
- **Canonicalize and verify containment.** Resolve the full target path and confirm that
  the resolved path is inside the canonical project root. Comparison must be done on the
  resolved paths, not on the strings that produced them, and must require a directory
  boundary so that a sibling directory whose name merely starts with the project root
  name is not accepted.
- **Not follow links out of the project.** Symlinks, Windows junctions, and any other
  reparse point whose target resolves outside the project root are refused. The updater
  must not write through them.
- **Confine every write to the project root.** Backups, temporary files and rollback data
  included. Nothing is written outside the target project, and the global installation is
  never touched by a project update.
- **Block when confinement cannot be verified.** If a path cannot be canonicalized, if a
  link target cannot be resolved, or if the check itself fails, the updater stops. It
  never proceeds on the assumption that the path is probably fine.

This is a **blocking requirement**: `UPDATE_SYSTEM_R1` cannot be considered done until
every one of these checks exists and is covered by tests, including negative tests with
absolute paths, `..` components, and a symlink or junction pointing outside the project.

### 7.2 Functional requirements

When it is built, in the `UPDATE_SYSTEM_R1` phase, it must:

- work from `.still/INSTALLATION.json`, **file by file**, never by copying whole directories;
- validate and confine every path as described in 7.1 before touching it;
- refuse to run against a `marker_schema_version` it does not understand;
- **preserve every path listed in `live_state_files`**, and never restore them from the
  template;
- treat `managed_blocks` as partial ownership: replace only the content between
  `STILL_PROJECT_INSTRUCTIONS_START` and `STILL_PROJECT_INSTRUCTIONS_END` in `CLAUDE.md` and
  `AGENTS.md`;
- support `-DryRun` as the default-safe path, showing exactly what would change;
- create a timestamped **backup** before writing anything;
- compute and show a **diff** for every file it intends to change;
- **detect conflicts** between local modifications and incoming changes, using SHA-256 over
  `managed_files`;
- never overwrite a file listed in `user_modified_files`, or any locally modified managed file,
  without explicit confirmation;
- **stop on conflict** instead of guessing;
- support **rollback** from the backup it created;
- update `.still/INSTALLATION.json` only after a successful update;
- verify the checksum of any downloaded asset before use, and block when it is absent;
- require human confirmation for every destructive step.

The same requirements apply to a future `update-global.ps1`, scoped to Still-owned global paths.

---

## 8. Rollback

### Project

1. Prefer version control: `git status`, `git diff`, `git restore` / `git checkout -- <path>`.
2. If the project is not under version control, the installers leave timestamped backups next
   to the replaced paths: `<path>.backup.<yyyyMMdd_HHmmss>`. Restore the ones you need.
3. Re-run `scripts/check-still.ps1` (or `.sh`) and confirm `READY`.
4. Restore `.still/INSTALLATION.json` to the version you rolled back to.

### Global

1. `install-global` moves the previous global paths aside as
   `~/.still/Claude_Codex_Integration.backup.<timestamp>`, `~/.claude/skills/still.backup.<timestamp>`
   and equivalents, and copies `~/.claude/CLAUDE.md` / `~/.codex/AGENTS.md` before editing them.
2. To roll back, remove the new path and move the backup back into place, or reinstall the
   older package version.
3. Verify with `verify-global.ps1` / `verify-global.sh` and confirm the reported version.
4. Restart Claude Code and Codex.

---

## 9. What must never happen

- No silent auto-update, and no update triggered by an assistant without the user asking.
- No downloading and executing remote code as part of a version check or an update.
- No treating `install-project` as a destructive updater on a live project.
- No replacing `live_state_files` from the template during an update.
- No overwriting user customizations without showing a diff and asking.
- No installing an asset whose checksum is missing or does not match.
- No writing outside the target project root during a project update, and no writing
  through a symlink, junction or reparse point that resolves outside it.
- No accepting absolute paths or `..` components from a marker or a package.
- No writing, reading, or transmitting credentials or secrets during an update.
- No hardcoded version strings in scripts or messages.
- No claiming a version that could not be verified. The honest answer is `unknown`.
- No reusing or moving a published release tag.
- No updating projects other than the one the user explicitly asked for.

---

## 10. Scope of this phase

**Done in `UPDATE_CONTRACT_R1` (including fix round `UPDATE_CONTRACT_R1_FIX_01`):**

- `VERSION` and `manifest.json#version` aligned to `2.9.2-beta`, a version that has never been
  published, so no existing tag is reused.
- `update_contract` and `repository` metadata in `manifest.json`, including a single
  checksum policy.
- Hardcoded versions removed from the scripts, from the project `STATUS.md` template, and from
  the global instruction blocks in `global/instructions/`. Everything either reports a detected
  version or `unknown`.
- `.still/INSTALLATION.json` designed, documented, and written by both project installers, with
  `managed_files` / `managed_blocks` / `live_state_files` / `user_modified_files`.
- Version reading in Bash rewritten to use a real JSON parser instead of text matching.
- JSON writing in Bash rewritten to escape every value, to encode control characters instead
  of deleting them, and to install the marker only after a real parser validated it.
- Path confinement for the future updater specified as a blocking requirement (section 7.1).
- `.gitattributes` line-ending policy (`*.sh` is LF, so the shell scripts run on macOS/Linux)
  and `.gitignore` excluding the repository's own root `.still/` working state.
- This document, [SECURITY.md](SECURITY.md), and
  [docs/GITHUB_PUBLISHING_GUIDE.md](docs/GITHUB_PUBLISHING_GUIDE.md).

**Deliberately not done, left to `UPDATE_SYSTEM_R1`:**

- `update-global.ps1` / `update-global.sh`.
- `update-project.ps1` / `update-project.sh`.
- Any update-check command that talks to GitHub.
- Release assets and published checksums.
- SHA-256 hashes in `managed_file_hashes`.
- Automatic maintenance of `user_modified_files`.
- Automatic backfill of `.still/INSTALLATION.json` into projects installed with older versions.
