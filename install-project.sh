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

echo "Activating Still v2.9 in project..."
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
