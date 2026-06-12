# AUDIT_QUEUE

Status: EMPTY
Mode: Assisted Handoff
Patch permission: READ_ONLY_AUDIT
Prepared by: None
Date: Not set

## Purpose
Claude must update this file after creating, editing, refactoring or deleting product files.

## Expected next state
When Claude implements something, this file must become:

```text
Status: PENDING_CODEX_AUDIT
```

Codex will read this file when the user says:

```text
Revisa este proyecto.
```
