# Installation Flows v2.9

## Global install flow

1. User downloads or clones `Claude_Codex_Integration`.
2. User asks Claude/Codex to install Still globally from that folder.
3. Assistant runs `install-global`.
4. Assistant closes with the global-only message.

Required global message:

```text
Still quedo instalado globalmente.

A partir de ahora, cada vez que abras un proyecto donde quieras usar Still:
1. Abre ese proyecto en VS Code, Claude Code o Codex.
2. Dile a Claude o Codex: Still, configura este proyecto para Claude+Codex_Integration.
3. Cuando la configuracion local termine, veras la guia de uso del proyecto.
```

## Project activation flow

1. User opens any target project.
2. User says: `Still, configura este proyecto para Claude+Codex_Integration.`
3. Assistant runs `install-project`.
4. Assistant closes with the project workflow message.

Required project message:

```text
Still quedó listo.

A partir de ahora:
1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en .still/AUDIT_QUEUE.md.
3. Abre Codex y dile: Revisa este proyecto.
4. Codex dejará el diagnóstico en .still/CODEX_REPORT.md y te mostrará un resumen claro en el chat.
5. Vuelve a Claude para corregir si hace falta.
```

## Important UX rule

Do not show the project workflow message after global installation. It belongs only after local project activation.
