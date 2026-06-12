# QUICKSTART — Claude_Codex_Integration v2.9

## 1. Install globally once

Open this package folder and ask Claude/Codex:

```text
Instala Claude_Codex_Integration / Still globalmente desde esta carpeta. No uses Python.
```

Expected after global installation:

```text
Still quedo instalado globalmente.

A partir de ahora, cada vez que abras un proyecto donde quieras usar Still:
1. Abre ese proyecto en VS Code, Claude Code o Codex.
2. Dile a Claude o Codex: Still, configura este proyecto para Claude+Codex_Integration.
3. Cuando la configuracion local termine, veras la guia de uso del proyecto.
```

## 2. Configure a project

Open the target project and ask:

```text
Still, configura este proyecto para Claude+Codex_Integration.
```

Expected after project activation:

```text
Still quedó listo.

A partir de ahora:
1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en .still/AUDIT_QUEUE.md.
3. Abre Codex y dile: Revisa este proyecto.
4. Codex dejará el diagnóstico en .still/CODEX_REPORT.md y te mostrará un resumen claro en el chat.
5. Vuelve a Claude para corregir si hace falta.
```

## 3. Test

In Claude:

```text
Crea solo un archivo llamado demo.html con una landing muy simple para una tienda de alimento para perros.
```

Expected:

- `demo.html` created;
- `.still/AUDIT_QUEUE.md` set to `PENDING_CODEX_AUDIT`;
- Claude tells you to open Codex and write `Revisa este proyecto`.

In Codex:

```text
Revisa este proyecto.
```

Expected:

- `.still/CODEX_REPORT.md` created/updated;
- chat summary shows `Status`, findings, impact and recommendation; PASS ends the task, NEEDS_FIX gives the exact prompt for Claude.
