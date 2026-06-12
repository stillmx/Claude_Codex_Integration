# Project Overview — Claude_Codex_Integration

## Primary function

Claude_Codex_Integration is a workflow layer for creating AI-assisted projects with built-in review.

It coordinates Claude and Codex inside the same project so one AI assistant does not build and approve its own work without independent validation.

## Operating principle

```text
Claude builds.
Codex audits.
Claude fixes only what is needed.
Codex validates.
The user keeps control.
```

## Why this matters

AI assistants can generate code, pages, apps, automations, and agents very quickly. The problem is that fast generation does not guarantee quality. A project can look complete while still having broken flows, mobile issues, accessibility problems, weak logic, or incomplete implementation details.

Claude_Codex_Integration makes the creation process safer by adding an audit step before the user considers a task complete.

## What Still means

Still is the activation command used after global installation.

The project name is:

```text
Claude_Codex_Integration
```

The command/phrase is:

```text
Still, configura este proyecto para Claude+Codex_Integration.
```

## Main benefits

- Reduces blind trust in one AI assistant.
- Adds an independent audit step through Codex.
- Forces Claude to prepare a handoff after product changes.
- Makes Codex explain findings in user-readable language.
- Preserves reports, status, and final result inside `.still/`.
- Works as an Assisted Handoff workflow, not as uncontrolled automation.

## Intended use cases

- Landing pages.
- Web apps.
- Mobile/web prototypes.
- AI agents.
- Automation systems.
- Scripts and tools.
- Plugin development.
- Internal operator systems.
- Any project where Claude can build and Codex can audit.

## Not included by design

The current version does not automatically launch Codex. It uses Assisted Handoff:

```text
Claude prepares the audit.
The user opens Codex and says: Revisa este proyecto.
```

This keeps the process transparent, controlled, and safer.
