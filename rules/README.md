# Rules

Rules are standards the agent should hold while it writes code: naming, error
handling, test structure, security defaults. They are declarative and always
apply. They are not procedures.

Skills are procedures — a sequence the agent runs when you invoke it. Rules say
_what good looks like_; skills say _what to do next_.

Language coding styles belong here, not in `skills/`.

## Layout

```text
rules/
├── common/          # Language-agnostic, loaded every session
│   ├── coding-style.md
│   ├── patterns.md
│   ├── testing.md
│   ├── security.md
│   └── git-workflow.md
├── typescript/      # Extends common/ for TypeScript
└── python/          # Extends common/ for Python
```

`common/` holds universal principles with no language-specific examples.
Language directories extend them with concrete tools, idioms, and code. Each
language file names the common file it extends.

## How Claude Code loads rules

Rules live in a project's `.claude/rules/` or a user's `~/.claude/rules/`. All
`.md` files are discovered recursively, so subdirectories are fine.

A rule with a `paths` frontmatter list loads only when Claude reads a file
matching one of its globs:

```markdown
---
paths:
  - "**/*.{ts,tsx}"
---

# TypeScript Coding Style
```

A rule with no `paths` field loads unconditionally at session start, at the same
priority as `.claude/CLAUDE.md`.

That difference is the whole design:

| Directory | `paths` | Context cost |
|---|---|---|
| `common/` | none | Every session, always |
| `typescript/`, `python/` | globs | Only when a matching file is read |

**Keep `common/` small.** Everything in it is on the session budget whether or
not it is relevant, and it shares that budget with the project's own `CLAUDE.md`.
`pnpm validate` reports the always-on line count and warns past 400 lines total.
Language directories can be as thorough as they need to be — they cost nothing
until they apply.

If a standard only matters for some file types, give it `paths` and put it in a
language directory. If it only matters during a specific task, it is a skill.

## Precedence

User rules (`~/.claude/rules/`) load before project rules (`.claude/rules/`), so
project rules win. Within nornkit, language rules override `common/` where
idioms differ — state the override explicitly rather than silently contradicting
the common file:

> Go uses pointer receivers for struct mutation. This overrides the immutability
> default in [common/coding-style.md](common/coding-style.md).

## Installing into a project

Plugins cannot ship rules — `rules` is not a plugin manifest field, and Claude
Code only reads `.claude/rules/` and `~/.claude/rules/`. So rules are copied
into the target project, where they are committed and shared with the team:

```bash
nornkit-rules typescript python
```

This writes `.claude/rules/nornkit/common/` plus one directory per language.

Copy whole directories. Never flatten them with `/*` — `common/` and each
language directory contain files with the same names, so flattening makes
language files overwrite the common rules and breaks the `../common/` links.

## Adding a language

1. Create `rules/<language>/`.
2. Add the four files that extend the common layer:
   - `coding-style.md` — formatter, linter, naming, error handling
   - `patterns.md` — idiomatic design patterns and anti-patterns
   - `security.md` — secret handling, injection, unsafe APIs
   - `testing.md` — framework, structure, coverage expectations
3. Give every file a `paths` list scoped to that language's source files.
4. Open each file with the extends note:

   ```markdown
   > Extends [common/coding-style.md](../common/coding-style.md) with
   > <Language>-specific rules.
   ```

5. Run `pnpm validate`.
