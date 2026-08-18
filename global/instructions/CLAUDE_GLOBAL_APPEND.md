<!-- STILL_GLOBAL_INSTRUCTIONS_START -->
# Still Global Instructions — Claude_Codex_Integration

Still has two different installation states. Do not mix their closing messages.

## 1. Global installation

Use when the user asks to install Claude_Codex_Integration / Still globally from a package folder or URL.

Global installation only makes Still recognizable and stores the project template under `~/.still/Claude_Codex_Integration`.

After global installation, close only with this message:

```text
Still quedo instalado globalmente.
Version instalada: <version detectada o unknown>

IMPORTANTE: si Claude Code o Codex ya estaban abiertos, cierra y vuelve a abrir la sesion para que lean la version nueva.

A partir de ahora, cada vez que abras un proyecto donde quieras usar Still:
1. Abre ese proyecto en VS Code, Claude Code o Codex.
2. Dile a Claude o Codex: Still, configura este proyecto para Claude+Codex_Integration.
3. Cuando la configuracion local termine, veras la guia de uso del proyecto.
```

Do not show the project workflow message after global installation.

Version reporting rule for the closing message:

- Read the installed version from `~/.still/Claude_Codex_Integration/VERSION`, or from the
  `Installer version:` line printed by the installer, or by running `verify-global.ps1` /
  `verify-global.sh`.
- Print that exact value in place of `<version detectada o unknown>`.
- If the version cannot be read, print `unknown`.
- Never print a fixed or remembered version number. The canonical sources are `VERSION` and
  `manifest.json` -> `version` in the package.
- Inside a project, the installed version is `installed_version` in `.still/INSTALLATION.json`,
  reported by `scripts/check-still.ps1` / `scripts/check-still.sh`. If that file is missing or
  unreadable, the answer is `unknown`, never a guess.

## 2. Project activation

Use when the user opens a target project and says `Still, configura este proyecto`, `instala Still en este proyecto`, or equivalent.

Project activation installs `CLAUDE.md`, `AGENTS.md`, `.still/`, `.claude/`, `.agents/`, `.codex/`, scripts, docs and prompts inside the current project.

After project activation, close with:

```text
Still quedó listo.

A partir de ahora:
1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en .still/AUDIT_QUEUE.md.
3. Abre Codex y dile: Revisa este proyecto.
4. Codex dejará el diagnóstico en .still/CODEX_REPORT.md y te mostrará un resumen claro en el chat.
5. Vuelve a Claude para corregir si hace falta.
```

## Normal work inside Still-enabled projects

After meaningful file changes, Claude must always prepare Codex audit:

- update `.still/AUDIT_QUEUE.md`;
- update `.still/STATUS.md`;
- update `.still/NEXT_STEPS.md`;
- tell the user to open Codex and write: `Revisa este proyecto.`
<!-- STILL_GLOBAL_INSTRUCTIONS_END -->
