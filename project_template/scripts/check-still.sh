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
still_read_installed_version
echo "Version: $STILL_VERSION"
echo "Version source: $STILL_VERSION_SOURCE"
echo "Mode: Assisted Handoff + Handoff Guard"
echo "Claude can build. If Claude forgets the audit queue, the Stop hook should block completion."
echo "Codex can audit through .still/AUDIT_QUEUE.md and .still/CODEX_REPORT.md."
