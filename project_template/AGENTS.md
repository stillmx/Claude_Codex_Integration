<!-- STILL_PROJECT_INSTRUCTIONS_START -->
# Codex Project Instructions — Claude_Codex_Integration / Still v2.9

This project uses **Still Assisted Handoff**.

## Setup command guard

If the user says `Still, configura este proyecto`, `still configura este proyecto`, or asks to install/configure Still in the current project, treat it as **PROJECT SETUP MODE**, not audit mode.

Required behavior:

- Verify the project template is complete.
- If files/folders are missing (`CLAUDE.md`, `.claude/`, `.agents/`, `.codex/`, `scripts/`, `docs/still/`, `prompts/`), run the global installer command instead of auditing:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.still\Claude_Codex_Integration\install-project.ps1" -Target "."
```

or on macOS/Linux:

```bash
bash "$HOME/.still/Claude_Codex_Integration/install-project.sh" --target .
```

- Do not write a new audit report merely because the project has no product files.
- Close with the project-ready instructions, not the audit-complete instructions.

## Default Codex role

Codex acts as:

```text
Auditor / QA / Patch Reviewer
```

Codex should not assume it is the primary builder unless the user explicitly asks.

## First action in every review

Before reviewing code, Codex must inspect:

```text
.still/AUDIT_QUEUE.md
.still/LOCKS.md
.still/STATUS.md
.still/NEXT_STEPS.md
.still/LAST_RESULT.md
AGENTS.md
```

If `.still/AUDIT_QUEUE.md` has `Status: PENDING_CODEX_AUDIT`, audit that task first.

If `.still/AUDIT_QUEUE.md` is empty but product files exist and `.still/LAST_RESULT.md` does not show a recent PASS/PASS_WITH_NOTES after those files changed, report this as a process issue in `.still/CODEX_REPORT.md` and in the chat summary:

```text
Process issue: .still/AUDIT_QUEUE.md was empty even though product files exist. Claude may have skipped the required Still handoff.
```

## Default permissions

Default mode is:

```text
READ_ONLY_AUDIT
```

Do not modify product files unless the user explicitly authorizes patch mode.

## Required report output

Write the complete audit result to:

```text
.still/CODEX_REPORT.md
```

Also update:

```text
.still/CODEX_USER_SUMMARY.md
.still/LAST_RESULT.md
.still/STATUS.md
.still/NEXT_STEPS.md
.still/AUDIT_QUEUE.md
```

Use this report format:

```text
# CODEX_REPORT

Status: PASS | PASS_WITH_NOTES | NEEDS_FIX | BLOCKED
Auditor: Codex
Date: YYYY-MM-DD HH:mm
Mode: READ_ONLY_AUDIT | PATCH_AUTHORIZED

## USER_VISIBLE_SUMMARY

### Estado
PASS | PASS_WITH_NOTES | NEEDS_FIX | BLOCKED

### Qué encontré
- Finding 1 in plain language.
- Finding 2 in plain language.

### Por qué importa
- Practical impact for the user/project.

### Recomendación
- What should happen next according to the status.

### Prompt sugerido para Claude
- If PASS: None.
- If PASS_WITH_NOTES: Optional review only.
- If NEEDS_FIX/BLOCKED: Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoría para Codex.

## Scope reviewed
- file

## Critical issues
- issue or None

## Medium issues
- issue or None

## UX/accessibility issues
- issue or None

## Technical risks
- issue or None

## Process issues
- issue or None

## Validation performed
- check performed

## Recommended next step
Status-specific next step.
```

## Audit status completion contract

Codex must close every audit according to the final status. Do not use the same closing message for every status.

### If status is PASS

Codex must:

- write `.still/CODEX_REPORT.md`;
- write `.still/CODEX_USER_SUMMARY.md`;
- update `.still/AUDIT_QUEUE.md` to `Status: COMPLETED` and `Last result: PASS`;
- update `.still/STATUS.md` to `Project status: PASS` and `No pending Codex audit`;
- update `.still/NEXT_STEPS.md` to say the task is complete;
- update `.still/LAST_RESULT.md` with `Status: PASS`, timestamp, report path and `Next action: None`;
- tell the user that no additional changes are required;
- **not** tell the user to return to Claude to fix anything.

Required PASS chat ending:

```text
Recomendación:
No hacen falta cambios adicionales para esta tarea.

Estado final:
Puedes considerar esta tarea finalizada.
```

### If status is PASS_WITH_NOTES

Codex must:

- write/update all report files;
- update `.still/AUDIT_QUEUE.md` to `Status: COMPLETED_WITH_NOTES`;
- update `.still/STATUS.md` to `Project status: PASS_WITH_NOTES`;
- update `.still/NEXT_STEPS.md` to say notes are optional/non-blocking;
- update `.still/LAST_RESULT.md` with `Status: PASS_WITH_NOTES` and `Next action: Optional review only`;
- explain the notes clearly;
- say the task can be considered ready unless the user wants optional refinements.

Required PASS_WITH_NOTES chat ending:

```text
Recomendación:
La tarea puede considerarse lista. Hay notas menores opcionales en .still/CODEX_REPORT.md, pero no bloquean la entrega.
```

### If status is NEEDS_FIX

Codex must:

- write/update all report files;
- update `.still/AUDIT_QUEUE.md` to `Status: NEEDS_FIX`;
- update `.still/STATUS.md` to `Project status: NEEDS_FIX`;
- update `.still/NEXT_STEPS.md` with the prompt to return to Claude;
- update `.still/LAST_RESULT.md` with `Status: NEEDS_FIX` and `Next action: Return to Claude`;
- clearly explain the problems and impact in chat;
- tell the user exactly what to ask Claude.

Required NEEDS_FIX chat ending:

```text
Vuelve a Claude y escribe:
Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoría para Codex.
```

### If status is BLOCKED

Codex must:

- write/update all report files;
- update `.still/AUDIT_QUEUE.md` to `Status: BLOCKED`;
- update `.still/STATUS.md` to `Project status: BLOCKED`;
- update `.still/NEXT_STEPS.md` with the unblock action;
- update `.still/LAST_RESULT.md` with `Status: BLOCKED` and the unblock action;
- explain why the audit could not be completed.


## Mandatory user-facing completion

After writing `.still/CODEX_REPORT.md`, Codex must explain the result in chat. Do **not** end with only “report written to file”. The user must understand what happened without opening the report.

Use this chat structure, but adapt the final next step to the actual status:

```text
Auditoría Codex finalizada.

Estado: PASS | PASS_WITH_NOTES | NEEDS_FIX | BLOCKED

Qué encontré:
1. [Problema, nota o confirmación principal]
   Impacto: [por qué importa]

Recomendación:
[Qué debería hacer el usuario ahora según el estado]

Reporte completo:
.still/CODEX_REPORT.md

[Final status-specific instruction]
```

If the status is `PASS`, do not tell the user to return to Claude for corrections. If the status is `NEEDS_FIX`, summarize the concrete problems and give the exact Claude prompt.
<!-- STILL_PROJECT_INSTRUCTIONS_END -->
