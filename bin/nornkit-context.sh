#!/usr/bin/env bash
# SessionStart hook: orient the agent when the cwd is a nornkit project.
# Silent (exit 0, no output) everywhere else.
set -euo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
marker="$root/.nornkit.json"
[ -f "$marker" ] || exit 0

# Read a top-level string field from the marker. No jq dependency.
field() { sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$marker" | head -1; }

name="$(field project)"

cat <<EOF
This repository is a nornkit project${name:+ ("$name")}. Read AGENTS.md and CLAUDE.md when present before making changes. Document locations and conventions come from .nornkit.json. Verify with nornkit-verify.
EOF
