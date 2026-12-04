#!/usr/bin/env bash
set -euo pipefail
SCRIPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STILL_HOME="$HOME/.still/Claude_Codex_Integration"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
SKIP_GLOBAL_INSTRUCTIONS="0"
NO_BACKUP="0"
VERSION="unknown"
[[ -f "$SCRIPT_ROOT/VERSION" ]] && VERSION="$(tr -d '\r\n' < "$SCRIPT_ROOT/VERSION")"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skip-global-instructions) SKIP_GLOBAL_INSTRUCTIONS="1"; shift ;;
    --no-backup) NO_BACKUP="1"; shift ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

for item in global project_template install-project.sh; do
  [[ -e "$SCRIPT_ROOT/$item" ]] || { echo "Package root is invalid. Missing: $item" >&2; exit 1; }
done

backup_and_remove() {
  local path="$1"
  if [[ -e "$path" ]]; then
    if [[ "$NO_BACKUP" == "1" ]]; then
      echo "Removing old Still path: $path"
      rm -rf "$path"
    else
      echo "Backing up old Still path: $path -> $path.backup.$TIMESTAMP"
      mv "$path" "$path.backup.$TIMESTAMP"
    fi
  fi
}

copy_dir_fresh() {
  local src="$1"
  local dst="$2"
  backup_and_remove "$dst"
  mkdir -p "$(dirname "$dst")"
  cp -R "$src" "$dst"
}

append_or_replace_block() {
  local target="$1"
  local source="$2"
  mkdir -p "$(dirname "$target")"
  if [[ -f "$target" ]]; then
    [[ "$NO_BACKUP" == "1" ]] || cp "$target" "$target.backup.$TIMESTAMP"
    if grep -q "STILL_GLOBAL_INSTRUCTIONS_START" "$target" && grep -q "STILL_GLOBAL_INSTRUCTIONS_END" "$target"; then
      awk -v src="$source" '
        BEGIN { while ((getline line < src) > 0) block = block line ORS }
        /<!-- STILL_GLOBAL_INSTRUCTIONS_START -->/ { printf "%s", block; inblock=1; next }
        /<!-- STILL_GLOBAL_INSTRUCTIONS_END -->/ { inblock=0; next }
        !inblock { print }
      ' "$target" > "$target.tmp.$TIMESTAMP"
      mv "$target.tmp.$TIMESTAMP" "$target"
      echo "Updated Still global instructions in: $target"
    else
      printf "\n\n" >> "$target"
      cat "$source" >> "$target"
      echo "Appended Still global instructions to: $target"
    fi
  else
    cat "$source" > "$target"
    echo "Created Still global instructions in: $target"
  fi
}

echo "Installing Claude_Codex_Integration / Still globally..."
echo "Installer version: $VERSION"
echo "Package root:      $SCRIPT_ROOT"
echo "Still home:        $STILL_HOME"

copy_dir_fresh "$SCRIPT_ROOT/global/claude/skills/still" "$HOME/.claude/skills/still"
copy_dir_fresh "$SCRIPT_ROOT/global/codex/skills/still" "$HOME/.agents/skills/still"
copy_dir_fresh "$SCRIPT_ROOT/global/codex/skills/still" "$HOME/.codex/skills/still"

backup_and_remove "$STILL_HOME"
mkdir -p "$STILL_HOME"
for item in project_template global docs README.md QUICKSTART.md INSTALL_WITH_AI.md UPDATE.md CHANGELOG.md SECURITY.md ARCHITECTURE.md manifest.json VERSION install-project.ps1 install-project.bat install-project.sh verify-global.ps1 verify-global.bat verify-global.sh; do
  [[ -e "$SCRIPT_ROOT/$item" ]] && cp -R "$SCRIPT_ROOT/$item" "$STILL_HOME/$item"
done
chmod +x "$STILL_HOME/install-project.sh" "$STILL_HOME/verify-global.sh" 2>/dev/null || true

if [[ "$SKIP_GLOBAL_INSTRUCTIONS" != "1" ]]; then
  append_or_replace_block "$HOME/.claude/CLAUDE.md" "$SCRIPT_ROOT/global/instructions/CLAUDE_GLOBAL_APPEND.md"
  append_or_replace_block "$HOME/.codex/AGENTS.md" "$SCRIPT_ROOT/global/instructions/AGENTS_GLOBAL_APPEND.md"
fi

echo ""
echo "Still quedo instalado globalmente."
echo "Version instalada: Claude_Codex_Integration v$VERSION."
echo ""
echo "IMPORTANTE: si Claude Code o Codex ya estaban abiertos, cierra y vuelve a abrir la sesion para que lean la version nueva."
echo ""
echo "A partir de ahora, cada vez que abras un proyecto donde quieras usar Still:"
echo "1. Abre ese proyecto en VS Code, Claude Code o Codex."
echo "2. Dile a Claude o Codex: Still, configura este proyecto para Claude+Codex_Integration."
echo "3. Cuando la configuracion local termine, veras la guia de uso del proyecto."
echo ""
echo "Para verificar la instalacion global:"
echo "bash \"$STILL_HOME/verify-global.sh\""
