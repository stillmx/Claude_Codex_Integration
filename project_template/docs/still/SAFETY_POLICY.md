# Still Safety Policy v2.9

## Codex default

Read-only audit.

Codex must not patch unless the user explicitly authorizes patch mode.

## Protected files

Do not modify without explicit approval:

- `.env` and secrets
- credentials
- deployment configs
- production database scripts
- destructive scripts
- billing/payment logic

## Required traceability

Claude must update the audit queue after meaningful work.
Codex must write a report after review.

No agent should claim final quality without traceable validation.
