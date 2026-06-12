# NEXT_STEPS

Still quedó listo.

Estas instrucciones aparecen después de la instalación local del proyecto, no después de la instalación global.

A partir de ahora:

1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en `.still/AUDIT_QUEUE.md`.
3. Abre Codex y dile: `Revisa este proyecto`.
4. Codex dejará el diagnóstico completo en `.still/CODEX_REPORT.md`.
5. Codex también debe explicarte en el chat qué encontró, por qué importa y qué hacer después.
6. Vuelve a Claude para corregir si hace falta.

## First test

Ask Claude:

```text
Crea solo un archivo llamado demo.html con una landing muy simple para una tienda de alimento para perros.
```

Expected Claude behavior:

- creates `demo.html`;
- updates `.still/AUDIT_QUEUE.md` to `PENDING_CODEX_AUDIT`;
- tells you to open Codex and write: `Revisa este proyecto`.

Expected Codex behavior after `Revisa este proyecto`:

- writes `.still/CODEX_REPORT.md`;
- optionally writes `.still/CODEX_USER_SUMMARY.md`;
- shows a clear chat summary with status, findings, impact, recommendation, and the exact next prompt for Claude.
