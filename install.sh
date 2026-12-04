#!/usr/bin/env bash
# Install the better-prompt skill into your user-level Claude Code skills.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"

DEST="$HOME/.claude/skills/better-prompt"
mkdir -p "$DEST"
cp "$ROOT/skill/SKILL.md" "$DEST/SKILL.md"
echo "installed: $DEST/SKILL.md"
echo "use:       /better-prompt <your rough task>   (append --no-run to print only)"
