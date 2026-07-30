#!/usr/bin/env bash
# Validate the nornkit package. The plugin root is the repository root.
set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

node -e '
  const fs = require("node:fs");
  for (const file of process.argv.slice(1)) {
    JSON.parse(fs.readFileSync(file, "utf8"));
    console.log(`valid json: ${file}`);
  }
' \
  "$ROOT/.agents/plugins/marketplace.json" \
  "$ROOT/.claude-plugin/marketplace.json" \
  "$ROOT/.claude-plugin/plugin.json" \
  "$ROOT/.codex-plugin/plugin.json" \
  "$ROOT/.mcp.json" \
  "$ROOT/.lsp.json" \
  "$ROOT/hooks/hooks.json"

# Skills: portable frontmatter, and a description specific enough to select on.
node -e '
  const fs = require("node:fs");
  const path = require("node:path");
  const root = process.argv[1];
  const dir = path.join(root, "skills");
  const skills = fs.existsSync(dir)
    ? fs.readdirSync(dir, { withFileTypes: true })
        .filter((e) => e.isDirectory() && fs.existsSync(path.join(dir, e.name, "SKILL.md")))
    : [];

  if (skills.length === 0) {
    console.log("no skills yet; skipped skill frontmatter check");
    process.exit(0);
  }

  const errors = [];
  const descriptions = new Map();

  for (const { name } of skills) {
    const file = path.join(dir, name, "SKILL.md");
    const text = fs.readFileSync(file, "utf8");
    const rel = path.relative(root, file);

    if (!text.startsWith("---\n")) {
      errors.push(`${rel}: frontmatter must open the file`);
      continue;
    }
    const end = text.indexOf("\n---", 4);
    if (end === -1) {
      errors.push(`${rel}: unterminated frontmatter`);
      continue;
    }
    const fm = text.slice(4, end);

    const nameField = /^name:[ \t]*(.+)$/m.exec(fm);
    const descField = /^description:[ \t]*(.+)$/m.exec(fm);

    if (!nameField) errors.push(`${rel}: missing name`);
    else if (nameField[1].trim() !== name) {
      errors.push(`${rel}: name "${nameField[1].trim()}" does not match directory "${name}"`);
    }

    if (!descField) {
      errors.push(`${rel}: missing description`);
    } else {
      const desc = descField[1].trim().replace(/^["\x27]|["\x27]$/g, "");
      // A vague description is worse than no skill: it fires on the wrong turns.
      if (desc.length < 40) {
        errors.push(`${rel}: description is ${desc.length} chars; state when to use the skill (min 40)`);
      }
      if (desc.length > 1024) {
        errors.push(`${rel}: description is ${desc.length} chars; move detail into the body (max 1024)`);
      }
      const key = desc.toLowerCase().slice(0, 60);
      if (descriptions.has(key)) {
        errors.push(`${rel}: description collides with ${descriptions.get(key)}; skills must be selectable apart`);
      } else {
        descriptions.set(key, rel);
      }
    }
  }

  if (errors.length) {
    for (const e of errors) console.error(`  ${e}`);
    console.error(`invalid skills: ${errors.length} problem(s)`);
    process.exit(1);
  }
  console.log(`valid skills: ${skills.length} checked`);
' "$ROOT"

# Rules: common/ is always-on, so it must stay unscoped and small; language rules
# must be path-scoped and must name the common file they extend.
node -e '
  const fs = require("node:fs");
  const path = require("node:path");
  const root = process.argv[1];
  const dir = path.join(root, "rules");
  if (!fs.existsSync(dir)) {
    console.log("no rules/ directory; skipped rules check");
    process.exit(0);
  }

  const errors = [];
  const warnings = [];
  let checked = 0;
  let alwaysOnLines = 0;

  const sets = fs.readdirSync(dir, { withFileTypes: true })
    .filter((e) => e.isDirectory())
    .map((e) => e.name);

  for (const set of sets) {
    for (const file of fs.readdirSync(path.join(dir, set)).filter((f) => f.endsWith(".md"))) {
      const full = path.join(dir, set, file);
      const rel = path.relative(root, full);
      const text = fs.readFileSync(full, "utf8");
      checked++;

      const hasFm = text.startsWith("---\n");
      const fmEnd = hasFm ? text.indexOf("\n---", 4) : -1;
      if (hasFm && fmEnd === -1) {
        errors.push(`${rel}: unterminated frontmatter`);
        continue;
      }
      const fm = hasFm ? text.slice(4, fmEnd) : "";
      const scoped = /^paths:/m.test(fm);

      if (set === "common") {
        if (scoped) {
          errors.push(`${rel}: common rules must not set paths; move it to a language directory`);
        }
        alwaysOnLines += text.split("\n").length;
      } else {
        if (!scoped) {
          errors.push(`${rel}: language rules need a paths list, or they load every session`);
        }
        if (!text.includes("../common/")) {
          errors.push(`${rel}: must name the common file it extends`);
        }
      }
    }
  }

  if (!sets.includes("common")) errors.push("rules/common is missing");

  // common/ shares the always-on instruction budget with the project CLAUDE.md.
  if (alwaysOnLines > 400) {
    warnings.push(`rules/common is ${alwaysOnLines} lines and loads every session; consider scoping some of it`);
  }

  if (errors.length) {
    for (const e of errors) console.error(`  ${e}`);
    console.error(`invalid rules: ${errors.length} problem(s)`);
    process.exit(1);
  }
  for (const w of warnings) console.log(`  warning: ${w}`);
  console.log(`valid rules: ${checked} files across ${sets.length} set(s), ${alwaysOnLines} always-on lines`);
' "$ROOT"

bash -n "$ROOT"/bin/*.sh "$ROOT/bin/nornkit-verify" "$ROOT/bin/nornkit-rules"
echo "valid shell syntax"

if command -v claude >/dev/null 2>&1; then
  claude plugin validate "$ROOT"
else
  echo "claude not installed; skipped Claude CLI validation"
fi
