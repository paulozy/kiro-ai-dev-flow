#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
KIRO_DIR="$HOME/.kiro"

echo "kiro-ai-dev-flow installer"
echo "repo:   $REPO_DIR"
echo "target: $KIRO_DIR"
echo ""

mkdir -p "$KIRO_DIR/agents" "$KIRO_DIR/steering" "$KIRO_DIR/prompts" "$KIRO_DIR/settings"

link_file() {
  local src="$1"
  local dst="$2"
  local name
  name="$(basename "$src")"

  if [ -L "$dst" ]; then
    local current
    current="$(readlink "$dst")"
    if [ "$current" = "$src" ]; then
      echo "  skip   $name (already linked)"
      return
    fi
    echo "  update $name (relink)"
    rm "$dst"
  elif [ -e "$dst" ]; then
    echo "  backup $name -> ${dst}.bak"
    mv "$dst" "${dst}.bak"
  else
    echo "  link   $name"
  fi

  ln -s "$src" "$dst"
}

echo "agents:"
for f in "$REPO_DIR"/.kiro/agents/*.json; do
  [ -f "$f" ] || continue
  link_file "$f" "$KIRO_DIR/agents/$(basename "$f")"
done

echo ""
echo "steering:"
for f in "$REPO_DIR"/.kiro/steering/*.md; do
  [ -f "$f" ] || continue
  link_file "$f" "$KIRO_DIR/steering/$(basename "$f")"
done

echo ""
echo "prompts:"
for f in "$REPO_DIR"/.kiro/prompts/*.md; do
  [ -f "$f" ] || continue
  link_file "$f" "$KIRO_DIR/prompts/$(basename "$f")"
done

echo ""
echo "mcp servers:"
SRC_MCP="$REPO_DIR/.kiro/settings/mcp.json"
DST_MCP="$KIRO_DIR/settings/mcp.json"

if [ ! -f "$DST_MCP" ]; then
  cp "$SRC_MCP" "$DST_MCP"
  echo "  copied mcp.json"
elif command -v jq >/dev/null 2>&1; then
  TMP="$(mktemp)"
  jq -s '.[0] * .[1]' "$DST_MCP" "$SRC_MCP" > "$TMP"
  cp "$DST_MCP" "${DST_MCP}.bak"
  mv "$TMP" "$DST_MCP"
  echo "  merged mcp.json (backup at ${DST_MCP}.bak)"
else
  cp "$DST_MCP" "${DST_MCP}.bak"
  cp "$SRC_MCP" "$DST_MCP"
  echo "  replaced mcp.json (backup at ${DST_MCP}.bak — install jq to merge instead)"
fi

echo ""
echo "done. restart kiro to pick up changes."
