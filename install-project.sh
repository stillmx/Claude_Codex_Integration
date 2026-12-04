#!/usr/bin/env bash
set -euo pipefail
SCRIPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FALLBACK_ROOT="$HOME/.still/Claude_Codex_Integration"
TARGET="."
FORCE="0"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --force) FORCE="1"; shift ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [[ -d "$SCRIPT_ROOT/project_template" ]]; then
  PACKAGE_ROOT="$SCRIPT_ROOT"
elif [[ -d "$FALLBACK_ROOT/project_template" ]]; then
  PACKAGE_ROOT="$FALLBACK_ROOT"
else
  echo "Cannot find project_template. Run install-global first or run this script from the package root." >&2
  exit 1
fi

TEMPLATE_ROOT="$PACKAGE_ROOT/project_template"
TARGET_PATH="$(cd "$TARGET" && pwd)"
PACKAGE_RESOLVED="$(cd "$PACKAGE_ROOT" && pwd)"

if [[ "$FORCE" != "1" && "$TARGET_PATH" == "$PACKAGE_RESOLVED" ]]; then
  echo "Refusing to install Still into the package source folder. Open your real project folder or pass --force." >&2
  exit 1
fi

append_or_create() {
  local target_file="$1"
  local source_file="$2"
  local marker="$3"
  if [[ -f "$target_file" ]]; then
    cp "$target_file" "$target_file.backup.$TIMESTAMP"
    echo "Backup created: $target_file.backup.$TIMESTAMP"
    if grep -q "$marker" "$target_file"; then
      awk -v src="$source_file" '
        BEGIN { while ((getline line < src) > 0) block = block line ORS }
        /<!-- STILL_PROJECT_INSTRUCTIONS_START -->/ { printf "%s", block; inblock=1; next }
        /<!-- STILL_PROJECT_INSTRUCTIONS_END -->/ { inblock=0; next }
        !inblock { print }
      ' "$target_file" > "$target_file.tmp.$TIMESTAMP"
      mv "$target_file.tmp.$TIMESTAMP" "$target_file"
      echo "Updated Still block in: $target_file"
      return
    fi
    printf "

" >> "$target_file"
    cat "$source_file" >> "$target_file"
    echo "Appended Still block to: $target_file"
  else
    cp "$source_file" "$target_file"
    echo "Created: $target_file"
  fi
}

copy_template_item() {
  local src="$1"
  local dst="$2"
  if [[ -e "$dst" ]]; then
    cp -R "$dst" "$dst.backup.$TIMESTAMP"
  fi
  rm -rf "$dst"
  cp -R "$src" "$dst"
}

PACKAGE_VERSION="unknown"
if [[ -f "$PACKAGE_ROOT/VERSION" ]]; then
  PACKAGE_VERSION="$(tr -d '\r\n' < "$PACKAGE_ROOT/VERSION")"
fi
SOURCE_REPO="unknown"
MANIFEST_VERSION=""
if [[ -f "$PACKAGE_ROOT/manifest.json" ]]; then
  # Line-oriented read: drop the line terminators so a CRLF manifest.json does not
  # carry a trailing CR into the recorded value. Nothing else is normalized here.
  SOURCE_REPO="$(sed -n 's/.*"repository"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$PACKAGE_ROOT/manifest.json" | head -n 1 | tr -d '\r\n')"
  [[ -n "$SOURCE_REPO" ]] || SOURCE_REPO="unknown"
  MANIFEST_VERSION="$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$PACKAGE_ROOT/manifest.json" | head -n 1)"
  if [[ -n "$MANIFEST_VERSION" && "$MANIFEST_VERSION" != "$PACKAGE_VERSION" ]]; then
    echo "WARNING: VERSION ($PACKAGE_VERSION) and manifest.json version ($MANIFEST_VERSION) do not match. See UPDATE.md."
  fi
fi

echo "Activating Still in project..."
echo "Package version: $PACKAGE_VERSION"
echo "Package root: $PACKAGE_ROOT"
echo "Project root: $TARGET_PATH"

append_or_create "$TARGET_PATH/CLAUDE.md" "$TEMPLATE_ROOT/CLAUDE.md" "STILL_PROJECT_INSTRUCTIONS_START"
append_or_create "$TARGET_PATH/AGENTS.md" "$TEMPLATE_ROOT/AGENTS.md" "STILL_PROJECT_INSTRUCTIONS_START"

shopt -s dotglob
for item in "$TEMPLATE_ROOT"/*; do
  name="$(basename "$item")"
  [[ "$name" == "CLAUDE.md" || "$name" == "AGENTS.md" ]] && continue
  copy_template_item "$item" "$TARGET_PATH/$name"
done
chmod +x "$TARGET_PATH/scripts/check-still.sh" || true
chmod +x "$TARGET_PATH/scripts/still-handoff-guard.sh" || true
chmod +x "$TARGET_PATH/scripts/still-queue-audit.sh" || true
if [[ -f "$TARGET_PATH/.claude/settings.unix.json" ]]; then
  cp "$TARGET_PATH/.claude/settings.unix.json" "$TARGET_PATH/.claude/settings.json"
fi

# Canonical per-project installation marker, read by scripts/check-still.sh and by any future
# updater. It records what Still installed. It never records or reads credentials.
#
# File classification:
#   managed_files    static files Still owns; a future updater may replace them after
#                    conflict detection.
#   managed_blocks   blocks Still owns inside files owned by the user; only the content
#                    between the markers may be replaced.
#   live_state_files handoff state written by Claude, Codex or the user during normal work.
#                    A future updater must PRESERVE these and never restore them from the
#                    template.
#
# The JSON is built through an escaping helper, never by raw interpolation, and it is
# validated with a real JSON parser when one is available. If validation fails, no marker
# is written and the installer reports it.

# Escape a string for use inside a JSON string literal.
#
# Policy: control characters are ENCODED as valid JSON escapes (\b, \t, \n, \f,
# \r and \u00XX), never deleted, and never dropped at the end of the value.
# Backslash and double quote are escaped as well.
#
# The value is converted to a byte stream with od before it is inspected, so the
# escaping does not depend on record or line handling: a trailing line feed is a
# byte like any other and is encoded as \n. LC_ALL=C keeps od and awk byte
# oriented, so UTF-8 sequences pass through unchanged instead of being reencoded.
#
# The generated file is validated by a real JSON parser before it is installed,
# so any defect here fails safe: no marker is written.
json_escape() {
  printf '%s' "$1" | LC_ALL=C od -An -v -tu1 | LC_ALL=C awk '
    BEGIN { ORS = "" }
    {
      for (i = 1; i <= NF; i++) {
        b = $i + 0
        if (b == 92) { printf "%s", "\\\\" }
        else if (b == 34) { printf "%s", "\\\"" }
        else if (b == 8) { printf "%s", "\\b" }
        else if (b == 9) { printf "%s", "\\t" }
        else if (b == 10) { printf "%s", "\\n" }
        else if (b == 12) { printf "%s", "\\f" }
        else if (b == 13) { printf "%s", "\\r" }
        else if (b < 32 || b == 127) { printf "%s%04x", "\\u", b }
        else { printf "%c", b }
      }
    }
  '
}

# Read paths from stdin and print them as indented JSON array items.
json_string_array_items() {
  json_first=1
  while IFS= read -r json_entry; do
    [ -n "$json_entry" ] || continue
    if [ "$json_first" = "1" ]; then json_first=0; else printf ',\n'; fi
    printf '    "%s"' "$(json_escape "$json_entry")"
  done
  [ "$json_first" = "1" ] || printf '\n'
}

# First real JSON parser available, or "none".
json_parser() {
  for json_candidate in python3 node jq python; do
    if command -v "$json_candidate" >/dev/null 2>&1; then
      printf '%s' "$json_candidate"
      return 0
    fi
  done
  printf '%s' "none"
  return 0
}

# 0 = valid JSON, 1 = invalid JSON, 2 = no parser available to check.
json_is_valid() {
  json_validator="$(json_parser)"
  case "$json_validator" in
    python3|python)
      "$json_validator" -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$1" >/dev/null 2>&1 || return 1
      ;;
    node)
      node -e "var fs=require('fs');JSON.parse(fs.readFileSync(process.argv[1],'utf8'));" "$1" >/dev/null 2>&1 || return 1
      ;;
    jq)
      jq -e . "$1" >/dev/null 2>&1 || return 1
      ;;
    *)
      return 2
      ;;
  esac
  return 0
}

if [[ -d "$TARGET_PATH/.still" ]]; then
  INSTALLED_AT="$(date '+%Y-%m-%dT%H:%M:%S%z')"
  MANAGED_TMP="$TARGET_PATH/.still/.still-managed.$TIMESTAMP"
  LIVE_TMP="$TARGET_PATH/.still/.still-live.$TIMESTAMP"
  MARKER_TMP="$TARGET_PATH/.still/INSTALLATION.json.tmp.$TIMESTAMP"
  : > "$MANAGED_TMP"
  : > "$LIVE_TMP"

  (cd "$TEMPLATE_ROOT" && find . -type f | sed 's|^\./||' | LC_ALL=C sort) | while IFS= read -r rel; do
    case "$rel" in
      CLAUDE.md|AGENTS.md) continue ;;
      .still/README.md) printf '%s\n' "$rel" >> "$MANAGED_TMP" ;;
      .still/*) printf '%s\n' "$rel" >> "$LIVE_TMP" ;;
      *) printf '%s\n' "$rel" >> "$MANAGED_TMP" ;;
    esac
  done

  {
    printf '{\n'
    printf '  "marker_schema_version": 1,\n'
    printf '  "installed_version": "%s",\n' "$(json_escape "$PACKAGE_VERSION")"
    printf '  "installed_at": "%s",\n' "$(json_escape "$INSTALLED_AT")"
    printf '  "source_repo": "%s",\n' "$(json_escape "$SOURCE_REPO")"
    printf '  "source_tag": "unknown",\n'
    printf '  "installer_version": "%s",\n' "$(json_escape "$PACKAGE_VERSION")"
    printf '  "installer": "install-project.sh",\n'
    printf '  "managed_files": [\n'
    json_string_array_items < "$MANAGED_TMP"
    printf '  ],\n'
    printf '  "managed_blocks": [\n'
    printf '    { "file": "CLAUDE.md", "start_marker": "<!-- STILL_PROJECT_INSTRUCTIONS_START -->", "end_marker": "<!-- STILL_PROJECT_INSTRUCTIONS_END -->" },\n'
    printf '    { "file": "AGENTS.md", "start_marker": "<!-- STILL_PROJECT_INSTRUCTIONS_START -->", "end_marker": "<!-- STILL_PROJECT_INSTRUCTIONS_END -->" }\n'
    printf '  ],\n'
    printf '  "live_state_files": [\n'
    json_string_array_items < "$LIVE_TMP"
    printf '  ],\n'
    printf '  "user_modified_files": [],\n'
    printf '  "managed_file_hashes": null,\n'
    printf '  "last_check_at": null,\n'
    printf '  "last_update_check_result": "never_checked"\n'
    printf '}\n'
  } > "$MARKER_TMP"

  rm -f "$MANAGED_TMP" "$LIVE_TMP"

  # A marker is installed only when a real JSON parser confirmed it is valid.
  # No parser available and invalid JSON are both refusals: the temporary file is
  # removed and the project is left without a marker. That is a supported state;
  # scripts/check-still.sh reports "Version: unknown" for it.
  MARKER_STATUS=0
  json_is_valid "$MARKER_TMP" || MARKER_STATUS="$?"
  case "$MARKER_STATUS" in
    0)
      mv "$MARKER_TMP" "$TARGET_PATH/.still/INSTALLATION.json"
      echo "Installation marker written: .still/INSTALLATION.json"
      ;;
    2)
      rm -f "$MARKER_TMP"
      echo "WARNING: INSTALLATION.json was not written because no JSON parser is available to validate it."
      echo "         Install python3, node or jq and re-run the installer if you want the marker."
      echo "         The project is installed and usable. scripts/check-still.sh will report version unknown."
      ;;
    *)
      rm -f "$MARKER_TMP"
      echo "WARNING: INSTALLATION.json was not written because the generated JSON did not validate."
      echo "         The project is installed and usable. scripts/check-still.sh will report version unknown."
      ;;
  esac
fi

echo ""
echo "Still project activation complete. This was setup mode, not audit mode."
echo "Handoff Guard active: .claude/settings.json -> scripts/still-handoff-guard.sh"
echo ""
echo "Still quedo listo."
echo ""
echo "A partir de ahora:"
echo "1. Usa Claude normalmente para construir."
echo "2. Claude dejara tareas de auditoria en .still/AUDIT_QUEUE.md."
echo "3. Abre Codex y dile: Revisa este proyecto."
echo "4. Codex dejara el diagnostico en .still/CODEX_REPORT.md."
echo "5. Codex tambien debe mostrarte en el chat que encontro, por que importa y que hacer despues."
echo "6. Vuelve a Claude para corregir si hace falta."
echo ""
echo "Run verification from project root:"
echo "./scripts/check-still.sh"
