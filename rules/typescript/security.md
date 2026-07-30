---
paths:
  - "**/*.{ts,tsx,mts,cts}"
  - "**/package.json"
---

# TypeScript Security

> Extends [common/security.md](../common/security.md) with TypeScript-specific
> rules.

## Never evaluate strings

No `eval`, no `new Function`, no `setTimeout("…")` with a string body. There is
always another way.

## Injection

- SQL: parameterised queries or a query builder. Never template a value into SQL,
  including identifiers — allowlist those against a known set.
- Shell: `execFile`/`spawn` with an argument array. Never `exec` with an
  interpolated string, and never `shell: true` with user input.
- Paths: `path.resolve` the candidate, then verify it is still inside the intended
  root before opening it.

## Prototype pollution

Never assign a user-controlled key into an object without checking it.
`__proto__`, `constructor`, and `prototype` are the attack. Use a `Map` for
user-keyed data, or `Object.create(null)` for a bare dictionary. Guard recursive
merges explicitly.

## Type safety is not input validation

Types vanish at runtime. An `as User` assertion on a request body enforces
nothing. Validate with a schema at every trust boundary — HTTP handlers, message
consumers, webhook receivers, `JSON.parse` results, and `localStorage` reads.

## Web

- Never assign untrusted content to `innerHTML`, `outerHTML`, or
  `dangerouslySetInnerHTML`. Set `textContent`, or sanitise with DOMPurify when
  markup is genuinely required.
- No secrets in client bundles. Anything reaching the browser is public,
  regardless of the environment variable prefix it arrived under.
- Cookies carrying a session: `httpOnly`, `secure`, `sameSite: "lax"` or stricter.

## Timing

Compare secrets, tokens, and signatures with `crypto.timingSafeEqual`. `===` on a
string leaks length and prefix through timing.

Generate tokens and identifiers with `crypto.randomUUID()` or
`crypto.getRandomValues()`. `Math.random()` is predictable and must never back
anything security-bearing.

## Dependencies

- Commit the lockfile. Run `pnpm audit` before a release.
- `pnpm install --frozen-lockfile` in CI.
- Review `postinstall` scripts on any new dependency.
- Prefer a few well-maintained dependencies over many small ones.
