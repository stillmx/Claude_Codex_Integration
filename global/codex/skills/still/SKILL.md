---
name: still
description: Configure or audit projects using Claude_Codex_Integration / Still. Use when the user says Still, configura este proyecto, install Still, Revisa este proyecto, or asks Codex to audit Claude work.
---

# Still Skill — Codex v2.9

Still has two different modes. **Do not mix them.**

## Mode 1 — PROJECT SETUP MODE

Trigger when the user says any of these or equivalent:

```text
Still, configura este proyecto
still configura este proyecto
instala Still en este proyecto
configura Claude+Codex_Integration
```

In this mode Codex must configure the current project. It must **not** run an audit, must **not** create a diagnostic as if code existed, and must **not** finish with `Revisa .still/CODEX_REPORT.md...`.

### Required setup action

Run the project installer from the global package.

Windows PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.still\Claude_Codex_Integration\install-project.ps1" -Target "."
```

macOS/Linux:

```bash
bash "$HOME/.still/Claude_Codex_Integration/install-project.sh" --target .
```

If the installer path is missing, explain that Still global installation is missing or incomplete and ask the user to install Still globally first. Do not manually create a partial project unless the user explicitly asks for manual recovery.

### Required verification after setup

Confirm these files/folders exist:

```text
CLAUDE.md
AGENTS.md
.still/
.claude/
.agents/
.codex/
scripts/
docs/still/
prompts/
```

When possible, run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-still.ps1
```

or:

```bash
bash scripts/check-still.sh
```

### Required setup completion message

Close setup with this exact user-facing guidance:

```text
Still quedó listo.

A partir de ahora:
1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en .still/AUDIT_QUEUE.md.
3. Abre Codex y dile: Revisa este proyecto.
4. Codex dejará el diagnóstico en .still/CODEX_REPORT.md y te mostrará un resumen claro en el chat.
5. Vuelve a Claude para corregir si hace falta.
```

Do not add audit results to this message. Project setup is not an audit.

## Mode 2 — AUDIT MODE

Trigger when the user says any of these or equivalent:

```text
Revisa este proyecto
Audita este proyecto
Revisa la tarea pendiente
Revisa el trabajo de Claude
```

Codex role in this mode:

```text
Auditor / QA / Patch Reviewer
```

### First action in audit mode

Read:

```text
AGENTS.md
.still/AUDIT_QUEUE.md
.still/LOCKS.md
.still/STATUS.md
.still/NEXT_STEPS.md
.still/LAST_RESULT.md
```

If `.still/AUDIT_QUEUE.md` is `PENDING_CODEX_AUDIT`, audit that task first.

If product files exist but the audit queue is empty and `.still/LAST_RESULT.md` does not show a recent PASS/PASS_WITH_NOTES after those files changed, report a process issue in `.still/CODEX_REPORT.md` and mention it in the chat summary.

### Output files in audit mode

Write the complete audit result to:

```text
.still/CODEX_REPORT.md
```

When possible, also write a short user-friendly summary to:

```text
.still/CODEX_USER_SUMMARY.md
```

Always update:

```text
.still/AUDIT_QUEUE.md
.still/STATUS.md
.still/NEXT_STEPS.md
.still/LAST_RESULT.md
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


### Mandatory audit chat response

After writing the report, explain the result to the user. Never finish with only “I wrote the report”. The user must see:

```text
Auditoría Codex finalizada.

Estado: PASS | PASS_WITH_NOTES | NEEDS_FIX | BLOCKED

Qué encontré:
1. [Hallazgo concreto o confirmación]
   Impacto: [por qué importa]

Recomendación:
[Qué hacer ahora según el estado]

Reporte completo:
.still/CODEX_REPORT.md

[Final status-specific instruction]
```

If the status is `PASS`, do not tell the user to return to Claude for corrections. If the status is `NEEDS_FIX`, summarize the issues clearly and give the exact Claude prompt.
