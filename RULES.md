# Rules

The format contract for everything in this repository. For the coding standards
nornkit *ships*, see [rules/](rules/README.md).

## Must always

- Put a standard in `rules/`, a procedure in `skills/`, and an inert file in
  `templates/`.
- Keep `rules/common/` short. It loads in every session of every project that
  installs it.
- Scope every language rule with `paths` frontmatter.
- Give every skill a description that says when to use it, distinct from every
  other skill's.
- Run `pnpm validate` before opening a pull request.
- Keep both host manifests in step. A change to one usually needs the other.

## Must never

- Nest the plugin under a subdirectory. Manifest paths must start with `./` and
  resolve inside the plugin root, which is the repository root.
- Add a `rules` key to a plugin manifest. It is not a plugin component.
- Flatten `rules/` when installing. `common/` and language directories share
  filenames, and language files link to `../common/`.
- Put host-specific instructions in a shared skill or rule.
- Hand-edit a vendored skill. Change `skills-lock.json` and run
  `pnpm skills:update`.
- Hardcode a project's document paths. Resolve them from `.nornkit.json`.
- Commit a secret, credential, or absolute local path.

## Rule format

- Rules live in `rules/common/<topic>.md` or `rules/<language>/<topic>.md`.
- Language files open with YAML frontmatter carrying a `paths` glob list, then a
  blockquote naming the common file they extend.
- `common/` files carry no frontmatter — they are unconditional by design.
- Topic filenames are stable across languages: `coding-style.md`, `patterns.md`,
  `security.md`, `testing.md`.
- State overrides explicitly. A language rule that contradicts `common/` says so
  and links to it.

## Skill format

- Skills live in `skills/<name>/SKILL.md`.
- Frontmatter carries `name` and `description` and nothing host-specific.
- `name` matches the directory. `description` is at least 40 characters and says
  when to use the skill.
- Bodies are short and procedural. Depth goes in `skills/<name>/references/`,
  which loads on demand.
- Prefer one skill with modes over several skills with overlapping descriptions.

## Agent format

- Agents live in `agents/*.md` with `name`, `description`, `tools`, and `model`
  frontmatter.
- Filenames are lowercase with hyphens and match the agent name.
- Every workflow that delegates to an agent also works without one.

## Hook format

- Hooks are registered in `hooks/hooks.json` with specific matchers, not
  catch-alls.
- Reference bundled scripts through `${CLAUDE_PLUGIN_ROOT}`.
- Exit non-zero only when blocking is intended. Messages must be actionable.

## Commits

Conventional commits, imperative mood: `feat(rules):`, `fix(bin):`, `docs:`.
One logical change per commit. Explain user-facing impact in the pull request.
