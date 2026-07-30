# Skills

Skills are procedures — a sequence the agent runs when invoked. One directory per
skill, at the repository root:

```text
skills/<skill-name>/SKILL.md
skills/<skill-name>/references/   # optional, loaded on demand
```

`SKILL.md` frontmatter must stay compatible with both hosts — use `name` and
`description`, plus only portable fields required by an upstream vendored skill.
`name` must match the directory. Claude Code invokes skills as `/nornkit:<skill>`
and Codex loads the same files from `./skills/`. Do not put host-specific
instructions in a skill; those belong in that host's manifest or directory.

## Not everything is a skill

Standards go in [`rules/`](../rules/README.md), not here. A language coding style,
a naming convention, a security default, a test structure requirement — those are
things the agent should hold while it works, not steps it runs. As a path-scoped
rule they enter context only when a matching file is open; as a skill they occupy
the session prompt forever.

Before adding a skill, check whether it is really:

- **A rule** — it describes what good looks like rather than what to do next.
- **A reference file** — it is only ever reached from inside another skill's
  workflow. Put it in that skill's `references/`.
- **A mode of an existing skill** — `/nornkit:review spec|diff` beats three skills
  whose descriptions overlap.
- **A template** — it is a file to copy, so it belongs in `templates/`.

## Budget

Every skill's `name` and `description` sit in the session prompt permanently, and
they compete for selection with every other installed plugin's skills. Context is
not the binding constraint; trigger collision is. Two skills a reader cannot tell
apart from their descriptions will not fire reliably, so aim for disjointness over
coverage:

- Workflow skills, triggered by intent verbs, collide fastest. Keep to 5–10.
- Technical skills, triggered by domain nouns, are naturally disjoint and scale
  further.
- Past roughly 25 skills in one plugin, split into a second plugin so a project
  only pays for the sets it uses.

`pnpm validate` enforces the mechanical part: a description of at least 40
characters that does not restate another skill's.

## Vendored skills

Vendored (third-party) skills are tracked in `skills-lock.json` at the repository
root. Update them with `pnpm skills:update` — never hand-edit them.
