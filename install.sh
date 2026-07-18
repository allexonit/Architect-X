#!/usr/bin/env bash
set -euo pipefail

SKILLS_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
SRC="$(cd "$(dirname "$0")" && pwd)/skills"

mkdir -p "$SKILLS_DIR"
cp -r "$SRC/architect-x" "$SKILLS_DIR/"
cp -r "$SRC/codex" "$SKILLS_DIR/"

echo "Installed skills to $SKILLS_DIR:"
echo "  - architect-x"
echo "  - codex"
echo
if command -v codex >/dev/null 2>&1; then
  echo "Codex CLI detected: $(codex --version)"
else
  echo "Codex CLI not found (optional). Install with: npm install -g @openai/codex"
fi
echo
echo "Optional: add the trigger snippet from README.md to ~/.claude/CLAUDE.md"
