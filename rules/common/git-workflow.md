# Git Workflow

## Branches

Work on a branch, never directly on the default branch. Name it
`<type>/<short-description>` — `fix/expired-token-refresh`.

## Commits

One logical change per commit. If the subject needs "and", split it.

Conventional commit subjects, imperative mood, no trailing period:

```text
feat(rules): add Python security rules
fix(bin): resolve plugin root from the script directory
docs(readme): correct the install path
```

Types: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`.

The body explains why the change was needed and anything a reviewer could not
infer from the diff. Skip the body when the subject is genuinely complete.

Never mix a functional change with a reformat in the same commit — it makes the
diff unreviewable.

## Before committing

- Run the project's checks and tests. Do not commit a red build.
- Read your own diff. Staged debug output, stray logging, and commented-out code
  are caught here.
- Confirm no secret, credential, or absolute local path is in the diff.
- Commit the lockfile alongside any dependency change.

## Never

- Force-push a shared branch.
- Rewrite published history.
- Commit generated artifacts, `node_modules`, or local editor and OS files.
- Commit an unrelated file that happened to be dirty in the working tree.

## Pull requests

The description states what changed, why, and how it was verified. Link the
issue. Call out anything a reviewer should look at closely — a schema change, a
migration, a behavioural difference the diff does not make obvious.
