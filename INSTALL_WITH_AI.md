# Install Claude_Codex_Integration / Still with Claude or Codex

Still has two different installation flows. Keep them separate.

For updating an existing installation, read [UPDATE.md](UPDATE.md) first. Installation and
update are different operations: do not ask an assistant to reinstall a project that already
has Still in order to update it, because the project installer overwrites `.still/` state and
local customizations.

## 1. Global installation

Use this when Still is not yet recognized on the machine.

```text
Instala Claude_Codex_Integration / Still globalmente desde esta carpeta.

Reglas:
- Esta es instalación global.
- No instales Still como proyecto local aquí.
- No uses Python.
- En Windows usa install-global.ps1 o install-global.bat.
- En macOS/Linux usa install-global.sh con bash.
- Al finalizar confirma que Still quedo instalado globalmente.
- No muestres todavía la guía “Usa Claude normalmente...”; esa guía corresponde a la instalación local del proyecto.
```

Required global post-install message:

```text
Still quedo instalado globalmente.

A partir de ahora, cada vez que abras un proyecto donde quieras usar Still:
1. Abre ese proyecto en VS Code, Claude Code o Codex.
2. Dile a Claude o Codex: Still, configura este proyecto para Claude+Codex_Integration.
3. Cuando la configuracion local termine, veras la guia de uso del proyecto.
```

## 2. Project activation

Use this after global installation, inside any target project.

```text
Still, configura este proyecto para Claude+Codex_Integration.

Reglas:
- El proyecto destino es la carpeta actualmente abierta.
- No uses Python.
- Instala CLAUDE.md, AGENTS.md, .still/, .claude/, .agents/, .codex/ y scripts/.
- Activa el Handoff Guard de Claude.
- Al finalizar ejecuta el verificador si es posible.
- Cierra con la guía para usuario normal.
```

Required project post-activation message:

```text
Still quedó listo.

A partir de ahora:
1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en .still/AUDIT_QUEUE.md.
3. Abre Codex y dile: Revisa este proyecto.
4. Codex dejará el diagnóstico en .still/CODEX_REPORT.md y te mostrará un resumen claro en el chat.
5. Vuelve a Claude para corregir si hace falta.
```

## 3. Updating an existing installation

There is no updater yet and no automatic update. See [UPDATE.md](UPDATE.md).

Rules for Claude and Codex:

```text
- No actualices Still automaticamente ni en segundo plano.
- No descargues ni ejecutes codigo remoto para comprobar la version.
- La version global se lee con verify-global.ps1 o verify-global.sh.
- La version del proyecto se lee de .still/INSTALLATION.json con scripts/check-still.
- Si no puedes verificar la version, di unknown. No inventes una version.
- No uses install-project como actualizador sobre un proyecto vivo.
- Toda actualizacion requiere confirmacion explicita del usuario y backup previo.
```
