# Still Setup vs Audit Contract — v2.9

Still has two user intents that must never be mixed.

## Project setup intent

Examples:

```text
Still, configura este proyecto
still configura este proyecto
instala Still en este proyecto
```

Expected behavior:

- Run the project installer from the global package.
- Install the full project template.
- Verify required files/folders.
- Do not audit.
- Do not write a real diagnostic to `.still/CODEX_REPORT.md`.
- Do not tell the user to return to Claude to fix a report.

Correct close:

```text
Still quedó listo.

A partir de ahora:
1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en .still/AUDIT_QUEUE.md.
3. Abre Codex y dile: Revisa este proyecto.
4. Codex dejará el diagnóstico en .still/CODEX_REPORT.md y te mostrará un resumen claro en el chat.
5. Vuelve a Claude para corregir si hace falta.
```

## Audit intent

Examples:

```text
Revisa este proyecto
Audita este proyecto
Revisa el trabajo de Claude
```

Expected behavior:

- Read `.still/AUDIT_QUEUE.md`, `.still/LOCKS.md`, `.still/STATUS.md`, `.still/NEXT_STEPS.md`, `.still/LAST_RESULT.md` and `AGENTS.md`.
- Audit in read-only mode unless patch mode is explicitly authorized.
- Write `.still/CODEX_REPORT.md`.
- Write/update `.still/CODEX_USER_SUMMARY.md`.
- Update `.still/AUDIT_QUEUE.md`, `.still/STATUS.md`, `.still/NEXT_STEPS.md`, and `.still/LAST_RESULT.md`.
- Explain findings to the user in the chat.

## Correct audit close by status

### PASS

```text
Auditoría Codex finalizada.
Estado: PASS
...
Recomendación:
No hacen falta cambios adicionales para esta tarea.

Estado final:
Puedes considerar esta tarea finalizada.
```

### PASS_WITH_NOTES

```text
Auditoría Codex finalizada.
Estado: PASS_WITH_NOTES
...
Recomendación:
La tarea puede considerarse lista. Hay notas menores opcionales en .still/CODEX_REPORT.md, pero no bloquean la entrega.
```

### NEEDS_FIX

```text
Auditoría Codex finalizada.
Estado: NEEDS_FIX
...
Vuelve a Claude y escribe:
Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoría para Codex.
```
