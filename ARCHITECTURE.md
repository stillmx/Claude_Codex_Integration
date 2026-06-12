# Architecture — Claude_Codex_Integration v2.9

## Goal

Make Claude and Codex collaborate inside any project with minimal user friction.

## Layers

1. Global Still installation
   - Claude skill: `still`
   - Codex skill: `still`
   - Stored package: `~/.still/Claude_Codex_Integration`

2. Project activation
   - `CLAUDE.md`
   - `AGENTS.md`
   - `.still/`
   - `.claude/settings.json`
   - handoff guard scripts

3. Assisted Handoff
   - Claude builds.
   - Claude prepares `.still/AUDIT_QUEUE.md`.
   - User opens Codex and says: `Revisa este proyecto`.
   - Codex writes `.still/CODEX_REPORT.md`.
   - Claude reviews/fixes.

## Handoff Guard

v2.9 adds a Claude Code Stop hook that checks whether product files exist while `.still/AUDIT_QUEUE.md` remains empty.

It does not run Codex.
It does not auto-audit.
It only prevents silent handoff failure.

## Status-aware audit completion

v2.9 adds `.still/LAST_RESULT.md` and status-aware audit closing.

Codex must close differently based on audit status:

- `PASS`: mark the audit completed and tell the user the task is finished.
- `PASS_WITH_NOTES`: mark completed with optional notes.
- `NEEDS_FIX`: send the user back to Claude with the exact correction prompt.
- `BLOCKED`: explain the blocker and unblock action.

The Handoff Guard uses `.still/LAST_RESULT.md` file freshness to avoid blocking normal Claude responses after a passing audit. If product files become newer than the latest passing result and no new `.still/AUDIT_QUEUE.md` is pending, the guard blocks completion and asks Claude to prepare a new handoff.
