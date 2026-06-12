#!/usr/bin/env sh
set -eu
SUMMARY="Audit latest Claude implementation"
FILES=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --summary) SUMMARY="$2"; shift 2 ;;
    --files) FILES="$2"; shift 2 ;;
    *) shift ;;
  esac
done
mkdir -p .still
NOW="$(date '+%Y-%m-%d %H:%M')"
if [ -n "$FILES" ]; then
  FILES_MD="$(printf '%s' "$FILES" | tr ',' '\n' | sed 's/^/- /')"
else
  FILES_MD="- Review latest product files changed by Claude"
fi
cat > .still/AUDIT_QUEUE.md <<EOF
# AUDIT_QUEUE

Status: PENDING_CODEX_AUDIT
Mode: Assisted Handoff
Patch permission: READ_ONLY_AUDIT
Prepared by: Claude
Date: $NOW

## Task for Codex
$SUMMARY

## Files changed by Claude
$FILES_MD

## Files Codex should review
$FILES_MD

## Risks to inspect
- responsive/layout issues
- broken interactions
- accessibility issues
- missing empty/error states
- security-sensitive patterns
- dependency/build/test issues
- edge cases

## Validation commands
- Manual review of the changed files.
- Run available build/test commands if the project defines them.

## Expected Codex output
Write audit findings to .still/CODEX_REPORT.md.

## Codex restrictions
- Read-only audit by default.
- Do not modify product files unless the user explicitly authorizes patch mode.
EOF
cat > .still/STATUS.md <<EOF
# STATUS

Project status: IMPLEMENTED_PENDING_CODEX_AUDIT
Still version: 2.9.0
Last builder: Claude
Last changed files:
$FILES_MD
Next step: Open Codex and write: Revisa este proyecto.
EOF
cat > .still/NEXT_STEPS.md <<EOF
# NEXT_STEPS

## For the user
Abre Codex en este mismo proyecto y escribe:

Revisa este proyecto.

## After Codex finishes
If Codex returns NEEDS_FIX, vuelve a Claude y escribe:

Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoría para Codex.

If Codex returns PASS, the task is complete.
EOF
cat > .still/LAST_RESULT.md <<EOF
# LAST_RESULT

Status: PENDING_CODEX_AUDIT
Auditor: Pending Codex
Timestamp: $NOW
Report: .still/CODEX_REPORT.md
Summary: .still/CODEX_USER_SUMMARY.md
Next action: Open Codex and say: Revisa este proyecto.
EOF
echo "Still audit queue prepared: .still/AUDIT_QUEUE.md"
