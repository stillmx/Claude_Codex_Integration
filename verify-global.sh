#!/usr/bin/env bash
set -euo pipefail
STILL_HOME="$HOME/.still/Claude_Codex_Integration"
missing=0
check_path() {
  local name="$1"
  local path="$2"
  if [[ -e "$path" ]]; then
    echo "OK: $name"
  else
    echo "MISSING: $name -> $path"
    missing=1
  fi
}
check_path "Still home" "$STILL_HOME"
check_path "Claude global skill" "$HOME/.claude/skills/still/SKILL.md"
check_path "Codex agents skill" "$HOME/.agents/skills/still/SKILL.md"
check_path "Codex skill" "$HOME/.codex/skills/still/SKILL.md"
check_path "Project installer SH" "$STILL_HOME/install-project.sh"
check_path "Project template" "$STILL_HOME/project_template"
version="unknown"
[[ -f "$STILL_HOME/VERSION" ]] && version="$(tr -d '\r\n' < "$STILL_HOME/VERSION")"
echo "Installed version: $version"
echo "Update checks are manual. See UPDATE.md in this folder or on GitHub."
if [[ "$missing" == "1" ]]; then
  echo "Result: NOT READY"
  exit 1
fi
echo "Result: READY"
echo "Next: open a project and say: Still, configura este proyecto para Claude+Codex_Integration."
