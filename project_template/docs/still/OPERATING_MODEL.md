# Still Operating Model v2.9

## Mode

Assisted Handoff.

No Auto Audit. No daemon. No background task runner.

## Claude

Claude is the builder/orchestrator.

After meaningful work, Claude must prepare Codex audit:

- `.still/AUDIT_QUEUE.md`
- `.still/STATUS.md`
- `.still/NEXT_STEPS.md`

Claude must tell the user:

```text
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.
```

## Codex

Codex is the auditor.

Codex reads `.still/AUDIT_QUEUE.md` and writes `.still/CODEX_REPORT.md`.

Codex is read-only by default.
