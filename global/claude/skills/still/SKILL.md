---
name: still
description: Configure Claude_Codex_Integration / Still in the current project. Use when the user says Still, install Still, configura este proyecto, or asks to set up Claude + Codex collaboration.
---

# Still Global Skill — Claude_Codex_Integration v2.9

Still is a coordination layer for Claude + Codex.

## Important distinction

There are two different actions:

1. **Global installation**: installs Still into the machine so Claude/Codex recognize it.
2. **Project activation**: installs Still into the current project so Claude builds and Codex audits.

Do not show the project workflow message after global installation. Show it only after project activation.

## When invoked in a project

Configure the current project using the globally installed package at:

```text
~/.still/Claude_Codex_Integration
```

Preferred Windows command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.still\Claude_Codex_Integration\install-project.ps1" -Target "."
```

Preferred macOS/Linux command:

```bash
bash "$HOME/.still/Claude_Codex_Integration/install-project.sh" --target .
```

## After project activation

Tell the user:

```text
Still quedó listo.

A partir de ahora:
1. Usa Claude normalmente para construir.
2. Claude dejará tareas de auditoría en .still/AUDIT_QUEUE.md.
3. Abre Codex y dile: Revisa este proyecto.
4. Codex dejará el diagnóstico en .still/CODEX_REPORT.md y te mostrará un resumen claro en el chat.
5. Vuelve a Claude para corregir si hace falta.
```

## Critical rule during normal work

After meaningful file changes, Claude must prepare `.still/AUDIT_QUEUE.md` and end with:

```text
Siguiente paso:
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.
```

Still includes a Handoff Guard hook to prevent Claude from silently finishing product changes without preparing the Codex audit queue.
