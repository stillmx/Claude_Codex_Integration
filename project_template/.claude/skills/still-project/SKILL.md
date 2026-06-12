---
name: still-project
description: Apply Still project rules. Use when coordinating Claude + Codex handoff in this project.
---

# Still Project Skill v2.9

Claude builds and must prepare Codex handoff after meaningful file changes.

Required files to update after implementation:

- `.still/AUDIT_QUEUE.md` with `Status: PENDING_CODEX_AUDIT`
- `.still/STATUS.md`
- `.still/NEXT_STEPS.md`

Required final user instruction:

```text
Siguiente paso:
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.
```
