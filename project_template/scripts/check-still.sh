#!/usr/bin/env sh
set -eu
missing=""
for item in CLAUDE.md AGENTS.md .still .still/AUDIT_QUEUE.md .still/CODEX_REPORT.md .still/CODEX_USER_SUMMARY.md .still/NEXT_STEPS.md .still/LAST_RESULT.md .claude/settings.json scripts/check-still.sh scripts/still-handoff-guard.sh scripts/still-queue-audit.sh; do
  if [ ! -e "$item" ]; then
    missing="$missing\n- $item"
  fi
done
if [ -n "$missing" ]; then
  echo "Still check: NOT READY"
  printf "Missing:%b\n" "$missing"
  exit 1
fi
if ! grep -q "still-handoff-guard" .claude/settings.json; then
  echo "Still check: NOT READY"
  echo "Missing handoff guard hook in .claude/settings.json"
  exit 1
fi
echo "Still check: READY"
echo "Version: 2.9.0"
echo "Mode: Assisted Handoff + Handoff Guard"
echo "Claude can build. If Claude forgets the audit queue, the Stop hook should block completion."
echo "Codex can audit through .still/AUDIT_QUEUE.md and .still/CODEX_REPORT.md."
