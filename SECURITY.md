# Security Policy

Claude_Codex_Integration is designed around Assisted Handoff, not silent automation.

## Safety principles

- Claude should not silently finish product changes without preparing Codex audit.
- Codex audits in read-only mode by default.
- Product files should not be modified by Codex unless explicitly authorized.
- Reports and audit results must remain traceable inside `.still/`.
- Dangerous actions such as API writes, deployment, secrets handling, database changes, or production operations require explicit user approval.

## Update safety

The full version and update contract lives in [UPDATE.md](UPDATE.md). The security rules are:

- **No silent auto-update.** Still never updates itself, and no assistant may update it
  without an explicit request from the user.
- **No remote code execution.** Checking for a new version means reading metadata, never
  downloading and running a script. Still does not fetch and execute remote code.
- **Human confirmation is mandatory.** Every update step that writes or replaces files
  requires explicit user confirmation, and a backup must exist before anything is replaced.
- **Verify checksums, or block.** A future automated updater must verify the SHA-256 of
  every release asset before installing it. If the checksum is missing, unreadable, or
  does not match, the updater blocks. There is no confirmation that overrides this.
  Manual installation from a locally downloaded package is outside the automated updater;
  users should verify the published checksum by hand before running an installer.
- **Fail safe.** If there is no internet, or GitHub does not answer, the correct behavior is
  to report that the check failed, change nothing, and continue working offline.
- **Preserve live state.** An update must never restore the handoff state listed in
  `live_state_files` (`.still/AUDIT_QUEUE.md`, `.still/STATUS.md`, `.still/LAST_RESULT.md`,
  the Codex reports) from the template. Losing an in-flight audit is a safety failure.
- **Never touch credentials.** Updates must not read, write, copy, or transmit secrets,
  tokens, or credentials. `.still/INSTALLATION.json` records file paths and versions only.
- **The project installer is not an updater.** `install-project.ps1` / `install-project.sh`
  copy whole directories and overwrite same-named files. They must not be used as an
  uncontrolled destructive update on a live project.
- **Never report a version that was not verified.** The installed version is read from
  `.still/INSTALLATION.json` with a real JSON parser. Text matching is not verification.
  If it cannot be parsed, the answer is `unknown`.
- **Never reuse a published release tag.** A tag identifies one exact content. Reusing or
  moving it makes version comparison meaningless.

## Path confinement for any future updater

Paths that come from `.still/INSTALLATION.json` or from a downloaded package are untrusted
input. A future `update-project` / `update-global` must:

- Reject absolute paths and any path containing a `..` component.
- Canonicalize and resolve every target path, and verify that it stays under the project
  root, comparing resolved paths at a directory boundary.
- Not follow symlinks, junctions, or other reparse points whose target resolves outside the
  project root, and never write through them.
- Confine every write, including backups, temporary files and rollback data, to the target
  project root. A project update never touches the global installation.
- Block if confinement cannot be verified. An unverifiable path is refused, never assumed
  safe.

These rules are blocking requirements for `UPDATE_SYSTEM_R1`. See
[UPDATE.md](UPDATE.md) section 7.1.

## Reporting security issues

Security reporting process is not finalized yet.

Temporary contact/owner:

**Ingeniero Informatico: STELMASZECK BORJAS**
