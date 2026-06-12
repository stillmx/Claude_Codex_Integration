#!/usr/bin/env sh
set -eu
PROJECT_ROOT="$(pwd)"
STILL_DIR="$PROJECT_ROOT/.still"
AUDIT_QUEUE="$STILL_DIR/AUDIT_QUEUE.md"
LAST_RESULT="$STILL_DIR/LAST_RESULT.md"

[ -d "$STILL_DIR" ] || exit 0
[ -f "$AUDIT_QUEUE" ] || exit 0

AUDIT_STATUS="$(awk '/^Status:/{print; exit}' "$AUDIT_QUEUE")"
printf '%s\n' "$AUDIT_STATUS" | grep -Eq '^Status:[[:space:]]*PENDING_CODEX_AUDIT' && exit 0

PRODUCT_FILES="$(find . -type f \
  ! -path './.still/*' \
  ! -path './.claude/*' \
  ! -path './.codex/*' \
  ! -path './.agents/*' \
  ! -path './.git/*' \
  ! -path './node_modules/*' \
  ! -path './vendor/*' \
  ! -path './dist/*' \
  ! -path './build/*' \
  ! -path './coverage/*' \
  ! -path './docs/*' \
  ! -path './prompts/*' \
  ! -path './scripts/*' \
  ! -name 'CLAUDE.md' \
  ! -name 'AGENTS.md' \
  ! -name 'README.md' \
  \( -name '*.html' -o -name '*.css' -o -name '*.js' -o -name '*.jsx' -o -name '*.ts' -o -name '*.tsx' -o -name '*.vue' -o -name '*.svelte' -o -name '*.py' -o -name '*.php' -o -name '*.go' -o -name '*.rs' -o -name '*.java' -o -name '*.cs' -o -name '*.json' -o -name '*.yml' -o -name '*.yaml' -o -name '*.sql' -o -name '*.mdx' \) | sed 's#^./##' | head -8)"

[ -n "$PRODUCT_FILES" ] || exit 0

# If Codex already produced PASS/PASS_WITH_NOTES after the latest product change, allow completion.
if [ -f "$LAST_RESULT" ]; then
  LAST_STATUS="$(awk '/^Status:/{print; exit}' "$LAST_RESULT")"
  if printf '%s\n' "$LAST_STATUS" | grep -Eq '^Status:[[:space:]]*(PASS|PASS_WITH_NOTES)'; then
  NEWER_THAN_RESULT="$(find . -type f \
    ! -path './.still/*' \
    ! -path './.claude/*' \
    ! -path './.codex/*' \
    ! -path './.agents/*' \
    ! -path './.git/*' \
    ! -path './node_modules/*' \
    ! -path './vendor/*' \
    ! -path './dist/*' \
    ! -path './build/*' \
    ! -path './coverage/*' \
    ! -path './docs/*' \
    ! -path './prompts/*' \
    ! -path './scripts/*' \
    ! -name 'CLAUDE.md' \
    ! -name 'AGENTS.md' \
    ! -name 'README.md' \
    -newer "$LAST_RESULT" \
    \( -name '*.html' -o -name '*.css' -o -name '*.js' -o -name '*.jsx' -o -name '*.ts' -o -name '*.tsx' -o -name '*.vue' -o -name '*.svelte' -o -name '*.py' -o -name '*.php' -o -name '*.go' -o -name '*.rs' -o -name '*.java' -o -name '*.cs' -o -name '*.json' -o -name '*.yml' -o -name '*.yaml' -o -name '*.sql' -o -name '*.mdx' \) | head -1)"
  [ -z "$NEWER_THAN_RESULT" ] && exit 0
  fi
fi

cat >&2 <<EOF2
STILL HANDOFF GUARD BLOCKED COMPLETION

Product files exist or changed after the latest passing Codex result, but .still/AUDIT_QUEUE.md is not PENDING_CODEX_AUDIT.

Before answering the user, prepare the Codex handoff:
1. Update .still/AUDIT_QUEUE.md with Status: PENDING_CODEX_AUDIT.
2. Include changed/relevant files, risks and validation steps.
3. Update .still/STATUS.md to IMPLEMENTED_PENDING_CODEX_AUDIT.
4. Update .still/NEXT_STEPS.md.
5. End your user response with:

Siguiente paso:
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.

Detected product files:
$PRODUCT_FILES
EOF2

exit 2
