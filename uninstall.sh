#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
KIRO_DIR="$HOME/.kiro"

echo "kiro-ai-dev-flow uninstaller"
echo ""

unlink_file() {
  local src="$1"
  local dst="$2"
  local name
  name="$(basename "$dst")"

  if [ -L "$dst" ]; then
    local current
    current="$(readlink "$dst")"
    if [ "$current" = "$src" ]; then
      rm "$dst"
      echo "  removed  $name"
      if [ -e "${dst}.bak" ]; then
        mv "${dst}.bak" "$dst"
        echo "  restored $name from backup"
      fi
      return
    fi
  fi
  echo "  skip     $name (not managed by kiro-ai-dev-flow)"
}

echo "agents:"
for f in "$REPO_DIR"/.kiro/agents/*.json; do
  [ -f "$f" ] || continue
  unlink_file "$f" "$KIRO_DIR/agents/$(basename "$f")"
done

echo ""
echo "steering:"
for f in "$REPO_DIR"/.kiro/steering/*.md; do
  [ -f "$f" ] || continue
  unlink_file "$f" "$KIRO_DIR/steering/$(basename "$f")"
done

echo ""
echo "prompts:"
for f in "$REPO_DIR"/.kiro/prompts/*.md; do
  [ -f "$f" ] || continue
  unlink_file "$f" "$KIRO_DIR/prompts/$(basename "$f")"
done

echo ""
echo "mcp servers:"
echo "  mcp.json was merged into $KIRO_DIR/settings/mcp.json — review and edit manually."
echo "  a backup may exist at $KIRO_DIR/settings/mcp.json.bak"

echo ""
echo "done."
