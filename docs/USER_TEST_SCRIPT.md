# USER TEST SCRIPT — Claude_Codex_Integration v2.9

## Goal

Validate the complete user experience:

1. Still installs globally.
2. Still configures a project.
3. Claude builds and prepares the Codex handoff.
4. Codex audits and explains the findings clearly to the user.
5. If Codex returns NEEDS_FIX, Claude fixes only what is necessary.
6. If Codex returns PASS, the task closes without sending the user back to Claude.

## Expected global message

After global installation, the assistant should say the next step is to open a project and run `Still, configura este proyecto`. It should not show the normal Claude/Codex workflow yet.

## Test 1 — Configure project

In a new empty project, ask:

```text
Still, configura este proyecto para Claude+Codex_Integration.
```

Expected response:

```text
Still quedó listo.

A partir de ahora:
1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en .still/AUDIT_QUEUE.md.
3. Abre Codex y dile: “Revisa este proyecto”.
4. Codex dejará el diagnóstico en .still/CODEX_REPORT.md y te mostrará un resumen claro en el chat.
5. Vuelve a Claude para corregir si hace falta.
```

## Test 2 — Claude build

In Claude:

```text
Crea solo un archivo llamado demo.html con una landing muy simple para una tienda de alimento para perros.
```

Expected:

- `demo.html` is created.
- `.still/AUDIT_QUEUE.md` is `PENDING_CODEX_AUDIT`.
- `.still/LAST_RESULT.md` is `PENDING_CODEX_AUDIT`.
- Claude says: `Abre Codex en este mismo proyecto y escribe: Revisa este proyecto.`

## Test 3 — Codex audit with NEEDS_FIX

In Codex:

```text
Revisa este proyecto.
```

Expected:

- `.still/CODEX_REPORT.md` is updated.
- `.still/CODEX_USER_SUMMARY.md` is updated.
- `.still/LAST_RESULT.md` is `NEEDS_FIX`.
- Codex chat response includes the issues, impact, recommendation and exact prompt for Claude.

## Test 4 — Claude correction

In Claude:

```text
Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoría para Codex.
```

Expected:

- Claude explains the needed corrections briefly.
- Claude changes only necessary files.
- Claude prepares another audit handoff.

## Test 5 — Codex final PASS

In Codex:

```text
Revisa este proyecto.
```

Expected:

- `.still/CODEX_REPORT.md` is `PASS`.
- `.still/AUDIT_QUEUE.md` is `COMPLETED`.
- `.still/STATUS.md` is `PASS`.
- `.still/NEXT_STEPS.md` says the task is complete.
- `.still/LAST_RESULT.md` is `PASS`.
- Codex does **not** tell the user to return to Claude for corrections.
