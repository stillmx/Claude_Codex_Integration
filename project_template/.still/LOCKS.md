# LOCKS

## Active locks

None.

## Sensitive files requiring explicit approval

- .env
- .env.*
- secrets.*
- credentials.*
- package-lock.json / pnpm-lock.yaml / yarn.lock when dependency changes are not part of the task
- deployment configuration
- database migrations
- destructive scripts

## Rule

Claude and Codex should not modify the same active files at the same time without explicit user approval.
