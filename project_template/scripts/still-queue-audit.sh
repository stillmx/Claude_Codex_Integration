#!/usr/bin/env sh
set -eu

# --- Still installed-version reader -----------------------------------------
# Reads installed_version from .still/INSTALLATION.json using a REAL JSON
# parser. Text matching is never used as validation. Every failure path
# (missing file, unreadable file, invalid JSON, missing or empty field, no
# parser available) yields "unknown", and never aborts the script.
still_json_parser() {
  for still_candidate in python3 node jq python; do
    if command -v "$still_candidate" >/dev/null 2>&1; then
      printf '%s' "$still_candidate"
      return 0
    fi
  done
  printf '%s' "none"
  return 0
}

# Sets STILL_VERSION and STILL_VERSION_SOURCE. Always returns 0.
still_read_installed_version() {
  still_marker=".still/INSTALLATION.json"
  STILL_VERSION="unknown"
  STILL_VERSION_SOURCE="not verifiable (missing .still/INSTALLATION.json)"
  still_value=""

  if [ ! -f "$still_marker" ]; then
    return 0
  fi
  if [ ! -r "$still_marker" ]; then
    STILL_VERSION_SOURCE="not verifiable (.still/INSTALLATION.json is not readable)"
    return 0
  fi

  still_parser="$(still_json_parser)"
  case "$still_parser" in
    python3|python)
      still_value="$("$still_parser" -c 'import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as handle:
        data = json.load(handle)
except Exception:
    sys.exit(1)
value = data.get("installed_version") if isinstance(data, dict) else None
if isinstance(value, str) and value.strip():
    print(value.strip())
else:
    sys.exit(1)' "$still_marker" 2>/dev/null)" || still_value=""
      ;;
    node)
      still_value="$(node -e "var fs=require('fs');var d;try{d=JSON.parse(fs.readFileSync(process.argv[1],'utf8'));}catch(e){process.exit(1);}var v=(d&&typeof d==='object'&&!Array.isArray(d))?d.installed_version:null;if(typeof v==='string'&&v.trim()){process.stdout.write(v.trim());}else{process.exit(1);}" "$still_marker" 2>/dev/null)" || still_value=""
      ;;
    jq)
      # Trim first, then require a non-empty result, so a value made only of
      # whitespace is rejected exactly like python3, node and PowerShell do.
      still_value="$(jq -er 'if (type == "object") and ((.installed_version | type) == "string") then (.installed_version | gsub("^\\s+|\\s+$"; "")) else empty end | select(length > 0)' "$still_marker" 2>/dev/null)" || still_value=""
      ;;
    *)
      STILL_VERSION_SOURCE="not verifiable (no JSON parser available: install python3, node or jq)"
      return 0
      ;;
  esac

  # Normalize the value that the parser returned: drop line terminators and trim
  # surrounding whitespace. This is post-parse normalization, never validation,
  # and it guarantees the same outcome for every parser branch: a value that is
  # empty or whitespace-only becomes "unknown", and a valid value surrounded by
  # whitespace is reported trimmed.
  still_value="$(printf '%s' "$still_value" | tr -d '\r\n' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
  if [ -n "$still_value" ]; then
    STILL_VERSION="$still_value"
    STILL_VERSION_SOURCE=".still/INSTALLATION.json (parsed with $still_parser)"
  else
    STILL_VERSION_SOURCE="not verifiable (.still/INSTALLATION.json is invalid JSON or has no installed_version)"
  fi
  return 0
}
# ----------------------------------------------------------------------------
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
still_read_installed_version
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
Still version: $STILL_VERSION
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
