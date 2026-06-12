# Codex Audit UX — Still v2.9

Codex must never leave the user blind after an audit.

Writing `.still/CODEX_REPORT.md` is required, but not enough. Codex must also explain the result in chat and close differently depending on the final status.

## Required chat structure

```text
Auditoría Codex finalizada.

Estado: PASS | PASS_WITH_NOTES | NEEDS_FIX | BLOCKED

Qué encontré:
1. [Hallazgo, nota o confirmación]
   Impacto: [por qué importa]

Recomendación:
[próximo paso según estado]

Reporte completo:
.still/CODEX_REPORT.md

[final según estado]
```

## Status meanings and required closing

### PASS

No important issues found.

Required close:

```text
Recomendación:
No hacen falta cambios adicionales para esta tarea.

Estado final:
Puedes considerar esta tarea finalizada.
```

Do not tell the user to return to Claude for fixes.

### PASS_WITH_NOTES

Usable/ready, with minor optional notes.

Required close:

```text
Recomendación:
La tarea puede considerarse lista. Hay notas menores opcionales en .still/CODEX_REPORT.md, pero no bloquean la entrega.
```

### NEEDS_FIX

The user should return to Claude for corrections.

Required close:

```text
Vuelve a Claude y escribe:
Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoría para Codex.
```

### BLOCKED

Codex could not complete the audit. Explain the blocker and the unblock action.

## Required file updates after every audit

Codex must update:

- `.still/CODEX_REPORT.md`
- `.still/CODEX_USER_SUMMARY.md`
- `.still/AUDIT_QUEUE.md`
- `.still/STATUS.md`
- `.still/NEXT_STEPS.md`
- `.still/LAST_RESULT.md`
