---
paths:
  - "**/*.{test,spec}.{ts,tsx,mts,cts}"
  - "**/vitest.config.*"
  - "**/jest.config.*"
---

# TypeScript Testing

> Extends [common/testing.md](../common/testing.md) with TypeScript-specific
> rules.

## Framework

Vitest. Colocate tests as `<name>.test.ts` beside the module under test.

Test files are held to the same type standard as source — no `any`, no
non-null assertions, no loosened compiler options for the test directory.

## Structure

`describe` names the unit; `it` names the behaviour:

```ts
describe("parseRetryAfter", () => {
  it("reads a delay in seconds", () => { … });
  it("returns undefined when the header is absent", () => { … });
  it("rejects a negative delay", () => { … });
});
```

Use `it.each` for table-driven cases rather than looping inside a single test —
each row reports independently.

## Assertions

- Assert on a specific value, not just truthiness. `toBe`/`toEqual` over
  `toBeTruthy`.
- Async rejection: `await expect(fn()).rejects.toThrow(SpecificError)`. Never
  `try`/`catch` with a bare `expect` in the catch — the test passes when nothing
  throws.
- Any test with no assertion is a bug.
- Snapshots only for genuinely stable, human-reviewed output. A snapshot nobody
  reads is a rubber stamp, and `-u` on a red test defeats the point.

## Doubles

- `vi.fn()` for injected collaborators. Assert on the calls you care about.
- `vi.mock` for module boundaries you do not own. Do not mock your own domain
  types — construct them.
- Control time with `vi.useFakeTimers()`; restore in `afterEach`. Never `await` a
  real sleep to wait for something.
- Reset state between tests: `restoreMocks: true` and `clearMocks: true` in the
  config, not manual teardown that drifts.

## Async

Always `await` the assertion. An unawaited async expectation resolves after the
test has already passed. Prefer `vi.waitFor` over polling loops.

## Type-level tests

Where a generic or inference boundary matters, assert it at compile time with
`expectTypeOf`. A runtime test cannot catch a type regression.
