<!-- STILL_GLOBAL_INSTRUCTIONS_START -->
# Still Global Instructions for Codex

Still has three different intents. Detect the intent first and do not mix them.

## 1. Global installation

Use only when the user asks to install Still globally from a package folder or URL.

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

Use when the user says `Still, configura este proyecto`, `still configura este proyecto`, `instala Still en este proyecto`, or equivalent.

Project activation is **not an audit**. Do not create an audit result. Do not tell the user to review `CODEX_REPORT.md` as if a diagnostic had been performed.

Required action:

- Run the globally installed project installer.
- Verify that the full project template was installed.
- If only `.still/` and `AGENTS.md` exist, the setup is incomplete. Run the installer again instead of auditing.

Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.still\Claude_Codex_Integration\install-project.ps1" -Target "."
```

macOS/Linux:

```bash
bash "$HOME/.still/Claude_Codex_Integration/install-project.sh" --target .
```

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

## 3. Audit role

Use only when the user says `Revisa este proyecto`, asks for an audit, or asks Codex to review Claude work.

Default role: Auditor / QA / Patch Reviewer.

Rules:
- Read project `AGENTS.md` first when present.
- Read `.still/AUDIT_QUEUE.md`, `.still/LOCKS.md`, `.still/STATUS.md`, `.still/NEXT_STEPS.md`, and `.still/LAST_RESULT.md` before auditing.
- Audit in read-only mode unless the user explicitly authorizes patch mode.
- Write the complete audit to `.still/CODEX_REPORT.md`.
- When possible, update `.still/CODEX_USER_SUMMARY.md`.
- Always update `.still/AUDIT_QUEUE.md`, `.still/STATUS.md`, `.still/NEXT_STEPS.md`, and `.still/LAST_RESULT.md` according to PASS/PASS_WITH_NOTES/NEEDS_FIX/BLOCKED.
- Always show the user a clear chat summary: status, findings, impact, recommendation, and the next step.
- If status is PASS, do not tell the user to return to Claude for fixes; say the task is finished.
- If status is NEEDS_FIX, tell the user exactly what to ask Claude.
- Never finish an audit by only saying that the report was written to a file.
<!-- STILL_GLOBAL_INSTRUCTIONS_END -->
