# Changelog

## v2.9.2-beta (unreleased)

Version and update contract (`UPDATE_CONTRACT_R1` and its fix round
`UPDATE_CONTRACT_R1_FIX_01`). No updater is included.

The tag `v2.9.2-beta` must be created only after the final commit of this phase and a
Codex audit that returns PASS. The previously published tags `v2.9.0-beta` and
`v2.9.1-beta` point at earlier commits and are never reused.

- Set `VERSION` and `manifest.json` version to `2.9.2-beta`. The published `v2.9.1-beta`
  release shipped `VERSION=2.9.0`, so version comparison was unreliable; the fix uses a
  version that has never been published instead of reusing an existing tag.
- Added `repository` and an `update_contract` block to `manifest.json`, with a single
  checksum policy: a future automated updater blocks when a checksum is missing or does
  not match, with no confirmation override.
- Removed hardcoded versions from `check-still`, `still-queue-audit`, `install-global`,
  `install-project`, the project `STATUS.md` template and the global instruction blocks in
  `global/instructions/`. Unverifiable versions now report `unknown`.
- Added the canonical per-project installation marker `.still/INSTALLATION.json`, written
  by both project installers, with `managed_files`, `managed_blocks`, `live_state_files`
  and `user_modified_files`, so a future updater can preserve live handoff state.
- `check-still.sh` and `still-queue-audit.sh` now read the marker with a real JSON parser
  (`python3`, `node` or `jq`) instead of text matching, and report `unknown` on any
  failure without aborting.
- `install-project.sh` now escapes every value it writes into the marker, encodes control
  characters as JSON escapes instead of deleting them, and installs the marker only after a
  real parser validated it. If the JSON does not validate, or if no parser is available to
  validate it, no marker is written and the installer says so; the project stays usable and
  reports version `unknown`.
- Documented path confinement as a blocking requirement for the future updater in `UPDATE.md`
  and `SECURITY.md`: no absolute paths, no `..` components, canonicalized targets inside the
  project root, no writing through symlinks, junctions or reparse points that leave the
  project, and block when confinement cannot be verified.
- Added `UPDATE.md` with the version contract, the safe update model, backup and rollback,
  the release checksum policy, and the requirements for a future `update-project`.
- Added `.gitattributes` (shell scripts are checked out with LF so they run on macOS and
  Linux) and `.gitignore` (the repository own root `.still/` working state is not part of
  the product).
- Updated `docs/GITHUB_PUBLISHING_GUIDE.md` to derive the tag from `VERSION` instead of a
  fixed `v2.9.0`.
- Documented in `SECURITY.md` that there is no silent auto-update and no remote code
  execution, and that the project installer must not be used as a destructive updater.
- Compatible with existing installations: projects without `.still/INSTALLATION.json` keep
  working and report `unknown`.

## v2.9.0

Documentation release.

- Added full project overview.
- Added credits for Ingeniero Informatico: STELMASZECK BORJAS.
- Added GitHub publishing guide.
- Updated README positioning around safe AI project creation.
- Kept v2.8 functional workflow unchanged.

## v2.8.0

- Hard reset global installation for stale Still versions.
- Corrected global installation message.
- Improved version verification.

## v2.6.0

- Added status-aware Codex closing.
- Added `.still/LAST_RESULT.md`.
- Improved PASS / NEEDS_FIX / PASS_WITH_NOTES behavior.

## v2.5.0

- Separated project setup mode from audit mode.
- Prevented Codex from treating `Still, configura este proyecto` as an audit task.

## v2.3.0

- Improved Codex user-visible audit summaries.

## v2.2.0

- Added Claude Handoff Guard.

## v2.0.0

- Added global installation + per-project activation model.
