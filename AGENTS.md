# Nornkit plugin repository

This repository packages one engineering toolkit for both Claude Code and Codex.

## Source of truth

**The repository root is the plugin root.** There is no nested plugin directory —
`skills/`, `rules/`, `agents/`, `hooks/`, `templates/`, and `bin/` all sit at the
top level, and both marketplace manifests point at `./`.

- `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` expose it to
  Claude Code.
- `.codex-plugin/plugin.json` and `.agents/plugins/marketplace.json` expose it to
  Codex.
- `skills/` and `rules/` are shared by both providers.
- `agents/`, `hooks/`, and `.lsp.json` are Claude-specific.

Plugin manifest paths must be relative to the plugin root and start with `./`,
which is why the plugin root has to be the repository root for root-level
`skills/` to load.

## Rules, skills, and templates

Three homes, three different loading models. Put a thing in the right one.

| | Holds | Loads |
|---|---|---|
| `rules/` | Standards: naming, error handling, test structure, security defaults | Always, or whenever a matching file is read |
| `skills/` | Procedures: a sequence the agent runs when invoked | On invocation, or when the description matches the task |
| `templates/` | Inert baselines a skill copies into a project | Never; a skill decides when to write one |

**Language coding styles are rules, not skills.** A TypeScript naming convention
is not a procedure the agent runs — it is a standard it holds while writing
TypeScript. Put it in `rules/typescript/`, scoped with `paths` frontmatter so it
loads only when a `.ts` file is in play. See [rules/README.md](rules/README.md).

The test: if it describes *what good looks like*, it is a rule. If it describes
*what to do next*, it is a skill. If it is a file to copy, it is a template.

Skills are the scarce resource. Every skill's `name` and `description` sit in the
session prompt permanently, and they compete for selection with every other
installed plugin's skills. Rules cost nothing until they apply. When something
could plausibly be either, make it a rule.

## Editing rules

- Keep skills short and procedural. Detailed reference material goes in the
  skill's own `references/` directory, in `templates/`, or in `rules/`.
- Before adding a skill, check it is not a rule, a reference file inside an
  existing skill, or a mode of one. Prefer `/nornkit:review spec|diff` over three
  near-identical skills — colliding descriptions mean neither fires reliably.
- Shared skill frontmatter must stay compatible with both hosts: use `name` and
  `description`, plus only portable fields required by an upstream vendored skill.
  `name` must match the directory. `description` must state when to use the skill,
  in at least 40 characters, and must not restate another skill's description.
- Do not require Claude-only environment variables from a shared skill. Refer to
  the plugin's templates conceptually and use host-provided plugin context when
  available.
- Named Claude agents are an optimization. Every workflow must include a fallback
  that can run inline or through the current host's subagent mechanism.
- Document locations are not hardcoded. A skill that reads or writes project
  documentation resolves the path from the project's `.nornkit.json` marker,
  naming a default only as a fallback.
- Vendored technical skills are tracked in `skills-lock.json`. Update them with
  `pnpm skills:update`; do not hand-edit them.
- Bump the version in both plugin manifests, both marketplace entries, and
  `package.json` for a release.

## Layout

| Path | Purpose | Hosts |
|---|---|---|
| `skills/` | Workflow and technical skills | Claude + Codex |
| `rules/` | Coding standards, common plus per-language | Claude + Codex |
| `templates/` | Baselines copied into target projects | Claude + Codex |
| `bin/` | Verification and maintenance scripts | Claude + Codex |
| `agents/` | Named role definitions | Claude |
| `hooks/hooks.json` | Session hook wiring | Claude |
| `.mcp.json` | MCP servers (none declared yet) | Claude + Codex |
| `.lsp.json` | Language servers (none declared yet) | Claude |

Cross-marketplace plugin dependencies, if any are needed, are declared in
`.claude-plugin/plugin.json` under `dependencies`, and the source marketplaces
must be listed in `.claude-plugin/marketplace.json` under
`allowCrossMarketplaceDependenciesOn`.

## Rules cannot ship with the plugin

`rules` is not a plugin manifest field. Claude Code reads rules only from a
project's `.claude/rules/` or a user's `~/.claude/rules/`, so installing the
plugin does not install its rules. `bin/nornkit-rules` copies them into the target
project, where they are committed and shared with the team:

```bash
nornkit-rules typescript python
```

Copy whole directories, never flatten them — `common/` and each language
directory contain files with the same names, and language files link to
`../common/`.

## Checks

```bash
pnpm validate
```

The script validates every manifest as JSON, checks skill frontmatter and
description quality, enforces the rules contract (`common/` unscoped, language
rules path-scoped and naming what they extend), reports the always-on rule line
count, and lints shell syntax. When the Claude Code CLI is installed it also runs
`claude plugin validate`. Inspect the final diff; documentation-only changes do
not require application tests.
