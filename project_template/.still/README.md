# .still

This folder coordinates Claude+Codex_Integration Assisted Handoff.

Important files:

- `AUDIT_QUEUE.md`: Claude prepares the audit task for Codex.
- `CODEX_REPORT.md`: Codex writes its audit report here.
- `NEXT_STEPS.md`: user-facing next action.
- `LAST_RESULT.md`: latest Codex audit result and next action.
- `STATUS.md`: current collaboration state.
- `LOCKS.md`: file ownership and safety locks.
- `INSTALLATION.json`: canonical record of the Still version installed in this project and of
  the files Still manages. Written by the project installer, read by `scripts/check-still`.
  See `UPDATE.md` in the Claude_Codex_Integration package.

v2.9 rule:

Claude must update `AUDIT_QUEUE.md`, `STATUS.md`, `NEXT_STEPS.md` and `LAST_RESULT.md` after meaningful implementation work. Codex must update `LAST_RESULT.md` after every audit.
