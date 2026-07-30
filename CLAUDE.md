# Claude Code guidance

Read `AGENTS.md` first. It is the provider-neutral source of truth for this
repository.

Claude-specific details:

- The Claude marketplace is `.claude-plugin/marketplace.json`.
- The installable plugin is the repository root. Manifest paths are relative to
  it and must start with `./`.
- Claude skills are invoked as `/nornkit:<skill>`.
- Claude agents are invoked as `nornkit:<agent>`.
- Hooks, agents, `.lsp.json`, and dependency declarations are Claude-only
  integration.
- Validate the package with `claude plugin validate .` and `pnpm validate`.

Rules are not a plugin component. `.claude-plugin/plugin.json` has no `rules`
field, and Claude Code reads rules only from `.claude/rules/` and
`~/.claude/rules/`. Installing nornkit does not install its rules — a project
gets them with `nornkit-rules <language>...`, which copies them into
`.claude/rules/nornkit/`.

Rule loading is what makes the rules-versus-skills split matter here:

- A rule with no `paths` frontmatter loads every session, at the same priority as
  `.claude/CLAUDE.md`. That is `rules/common/`.
- A rule with a `paths` glob list loads only when Claude reads a matching file.
  That is every language directory.
- A skill's `name` and `description` sit in the session prompt permanently; only
  its body is deferred until invocation.

So a language coding standard costs nothing as a path-scoped rule and costs
context in every unrelated session as a skill. Write it as a rule.

Run `/context` in a session to confirm which rules and memory files actually
loaded.
