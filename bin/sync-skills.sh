#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILLS_DIR="$REPO_ROOT/skills"

mkdir -p "$SKILLS_DIR"

# The skills CLI stages updates at the repository root. Copy only that staged
# skill directory; never remove the root .agents directory because it also
# contains the Codex marketplace manifest.
if [[ -d "$REPO_ROOT/.agents/skills" ]]; then
  echo "Syncing from .agents/skills/ ..."
  cp -r "$REPO_ROOT/.agents/skills/." "$SKILLS_DIR/"
  rm -rf "$REPO_ROOT/.agents/skills"
  echo "Done. Removed staged .agents/skills/"
else
  echo "No .agents/skills/ found — skipping"
fi

# Claude-oriented skill installers may stage files here instead.
if [[ -d "$REPO_ROOT/.claude/skills" ]]; then
  echo "Syncing from .claude/skills/ ..."
  cp -r "$REPO_ROOT/.claude/skills/." "$SKILLS_DIR/"
  rm -rf "$REPO_ROOT/.claude/skills"
  echo "Done. Removed staged .claude/skills/"
else
  echo "No .claude/skills/ found — skipping"
fi

echo "skills/ is up to date."
