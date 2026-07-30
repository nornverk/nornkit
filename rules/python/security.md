---
paths:
  - "**/*.{py,pyi}"
  - "**/pyproject.toml"
  - "**/requirements*.txt"
---

# Python Security

> Extends [common/security.md](../common/security.md) with Python-specific rules.

## Never execute strings

No `eval`, no `exec`, no `compile` on anything derived from input. `__import__`
with a dynamic name is the same hazard.

## Deserialization

- Never `pickle.load`, `marshal.load`, or `shelve` on untrusted data. Pickle
  executes arbitrary code by design.
- `yaml.safe_load`, never `yaml.load` — the default loader constructs Python
  objects.
- `json` is safe to parse; validate the result before use.

## Subprocess

Pass an argument list, never `shell=True`:

```python
# WRONG — shell injection
subprocess.run(f"git checkout {branch}", shell=True)

# RIGHT
subprocess.run(["git", "checkout", branch], check=True)
```

Always set `check=True` or inspect the return code — a silent non-zero exit is a
bug waiting to surface elsewhere.

## SQL

Parameterised queries only:

```python
cur.execute("SELECT * FROM users WHERE email = %s", (email,))
```

Never an f-string, `%`, or `+` in a query. With an ORM, use the query API rather
than `text()` with interpolation. Identifiers cannot be parameterised — allowlist
them against a known set.

## Paths and archives

`Path.resolve()` a user-supplied path and confirm it is still relative to the
intended root before opening it. When extracting an archive, validate every member
name first — `tarfile` and `zipfile` will happily write outside the destination
via `../` entries or absolute paths.

## Randomness and comparison

- `secrets` for tokens, keys, and identifiers. `random` is a Mersenne Twister and
  fully predictable from observed output.
- `hmac.compare_digest` for secrets, tokens, and signatures. `==` on a string
  leaks through timing.
- Passwords: Argon2 or bcrypt via `passlib`. Never a bare hash, with or without a
  salt.

## Requests

Set a timeout on every outbound call — the default is no timeout, which hangs the
process indefinitely. Never `verify=False`.

## Dependencies

Pin with a lockfile (uv or Poetry) and commit it. Run `pip-audit` before a
release. Install with the frozen lockfile in CI.

## Debug and logging

Never ship `debug=True` in a web framework — the debugger page is remote code
execution. Never log a request body, token, or password; filter before the log
call. Never `assert` for a security check: `-O` strips assertions.
