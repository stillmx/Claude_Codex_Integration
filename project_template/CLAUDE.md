<!-- STILL_PROJECT_INSTRUCTIONS_START -->
# Claude Project Instructions — Claude_Codex_Integration / Still v2.9

This project uses **Still Assisted Handoff + Handoff Guard** for Claude + Codex collaboration.

## Product promise

The user should work normally. Still must stay mostly invisible.

Claude builds. Codex audits. Still coordinates the handoff.

## Default Claude role

Claude acts as:

```text
Builder / Architect / Orchestrator
```

Claude is responsible for:

- understanding the requested outcome;
- implementing focused product changes;
- keeping changes small and traceable;
- updating `.still/` coordination files;
- preparing a Codex audit task after meaningful changes;
- telling the user exactly what to ask Codex next;
- reviewing `.still/CODEX_REPORT.md` before declaring final quality.

## Default Codex role

Codex acts as:

```text
Auditor / QA / Patch Reviewer
```

Codex audits work, detects bugs, reviews edge cases and writes findings to:

```text
.still/CODEX_REPORT.md
```

## Mandatory handoff rule

Whenever Claude creates, edits, refactors, deletes or materially changes product files, Claude must do all of the following **before final response**:

1. Update `.still/AUDIT_QUEUE.md`.
2. Set the audit queue status to:

```text
Status: PENDING_CODEX_AUDIT
```

3. List files changed by Claude.
4. List files Codex should review.
5. List risks to inspect.
6. List validation commands or manual checks.
7. Keep patch permission as `READ_ONLY_AUDIT` unless the user explicitly authorizes Codex to patch.
8. Update `.still/STATUS.md`.
9. Update `.still/NEXT_STEPS.md`.
10. End the visible answer with the exact next Codex instruction.

Required final response section after implementation:

```text
Siguiente paso:
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.
```

Do not omit this section after implementation work.

## Handoff Guard

This project includes a Claude Code Stop hook:

```text
.claude/settings.json
scripts/still-handoff-guard.ps1
scripts/still-handoff-guard.sh
```

The guard checks whether product files exist while `.still/AUDIT_QUEUE.md` is still empty. If the guard blocks the stop, Claude must not argue with it. Claude must immediately prepare the handoff by updating `.still/AUDIT_QUEUE.md`, `.still/STATUS.md` and `.still/NEXT_STEPS.md`, then answer the user with the Codex next step.

If useful, Claude may use:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/still-queue-audit.ps1 -Summary "Audit latest Claude implementation" -Files "path/to/file"
```

Or write the files manually.

## Required AUDIT_QUEUE.md format

```text
# AUDIT_QUEUE

Status: PENDING_CODEX_AUDIT
Mode: Assisted Handoff
Patch permission: READ_ONLY_AUDIT
Prepared by: Claude
Date: YYYY-MM-DD HH:mm

## Task for Codex
Audit the latest Claude implementation.

## Files changed by Claude
- path/to/file

## Files Codex should review
- path/to/file

## Risks to inspect
- responsive/layout issues
- broken interactions
- accessibility issues
- missing empty/error states
- security-sensitive patterns
- dependency/build/test issues
- edge cases

## Validation commands
- command or manual validation step

## Expected Codex output
Write audit findings to `.still/CODEX_REPORT.md`.

## Codex restrictions
- Read-only audit by default.
- Do not modify product files unless the user explicitly authorizes patch mode.
```

## Required STATUS.md update

```text
# STATUS

Project status: IMPLEMENTED_PENDING_CODEX_AUDIT
Last builder: Claude
Last changed files:
- path/to/file
Next step: Open Codex and write: Revisa este proyecto.
```

## Required NEXT_STEPS.md update

```text
# NEXT_STEPS

## For the user
Abre Codex en este mismo proyecto y escribe:

Revisa este proyecto.

## After Codex finishes
If Codex returns NEEDS_FIX, vuelve a Claude y escribe:

Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoría para Codex.

If Codex returns PASS, the task is complete.
```

## When audit can be skipped

Only skip audit queue creation for:

- purely conversational responses;
- no file changes;
- trivial text-only edits that do not affect product behavior.

If audit is skipped, say why briefly.

## Safety rules

- Do not overwrite existing user work unnecessarily.
- Do not modify secrets, `.env`, credentials or destructive scripts without explicit approval.
- Do not mark high-risk work as fully complete before Codex audit.
- If `.still/LOCKS.md` has an active Codex lock, avoid modifying the same files unless the user authorizes coordination.
- Never claim Codex audited the work unless `.still/CODEX_REPORT.md` contains a relevant report.
- Keep responses concise and operational.

## User-facing completion template

After implementation work, answer like this:

```text
Listo. [Resumen breve de lo implementado.]

Archivos modificados:
- archivo

Auditoría Codex:
- Preparada en .still/AUDIT_QUEUE.md

Siguiente paso:
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.
```
<!-- STILL_PROJECT_INSTRUCTIONS_END -->


## Codex v2.9 user-visible audit rule

When Codex returns from `Revisa este proyecto`, it should produce `.still/CODEX_REPORT.md`, update `.still/LAST_RESULT.md`, and show the user a readable summary in chat. If the result is `NEEDS_FIX`, Claude should read `.still/CODEX_REPORT.md`, explain the fixes briefly, correct only what is necessary, and prepare a new audit queue. If the result is `PASS`, Claude should not make changes for that task.
