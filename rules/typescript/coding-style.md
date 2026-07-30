---
paths:
  - "**/*.{ts,tsx,mts,cts}"
  - "**/tsconfig*.json"
---

# TypeScript Coding Style

> Extends [common/coding-style.md](../common/coding-style.md) with
> TypeScript-specific rules.

## Compiler settings

`strict: true` is the floor. Also enable:

- `noUncheckedIndexedAccess` — indexing returns `T | undefined`, which is the truth
- `exactOptionalPropertyTypes` — `?:` and `| undefined` stop being conflated
- `noImplicitOverride`, `noFallthroughCasesInSwitch`
- `verbatimModuleSyntax` — makes type-only imports explicit
- `isolatedModules`

Never weaken these per-file. A file that needs `strict` off is a file that needs
fixing.

## Types

- Never write `any`. Use `unknown` and narrow. If you truly need an escape hatch,
  `@ts-expect-error` with a reason on the line above — it fails when the
  underlying problem is fixed, unlike `@ts-ignore`.
- No non-null assertions (`!`). Narrow with a check, or make the type honest.
- No type assertions (`as`) to force a shape. `as const` and `as unknown as` at a
  validated boundary are the exceptions.
- Prefer `type` for unions, functions, and mapped types; `interface` for object
  shapes that may be extended or implemented. Be consistent within a file.
- Do not annotate what is inferred. Annotate function parameters, return types on
  exported functions, and empty collection literals.
- Import types with `import type { … }`.

## Unions over optional fields

Model state as a discriminated union rather than a bag of optional properties:

```ts
// GOOD — three states, three shapes
type Fetch<T> =
  | { status: "loading" }
  | { status: "ready"; data: T }
  | { status: "failed"; error: Error };

// BAD — eight combinations, five of them meaningless
type Fetch<T> = { loading?: boolean; data?: T; error?: Error };
```

Switch on the discriminant and let the `never` case enforce exhaustiveness.

## Nullability

- `undefined` for absent values. Reserve `null` for wire formats that require it.
- `??` and `?.` over `||` and `&&` chains — `||` swallows `0` and `""`.
- Compare with `===`. The one exception is `== null` to catch both nullish values.

## Async

- `async`/`await`, not `.then()` chains.
- Never leave a promise unawaited. If a background task is deliberate, say so:
  `void doWork()` with a comment, and handle its rejection.
- Independent awaits run concurrently with `Promise.all`. Sequential awaits in a
  loop are usually an accident.
- `Promise.allSettled` when partial failure is acceptable — `Promise.all` rejects
  on the first failure and abandons the rest.

## Modules

- Named exports. A default export gets renamed at every import site.
- No barrel (`index.ts`) re-export files. They defeat tree-shaking and create
  import cycles.
- No side effects at module scope beyond declarations.

## Tooling

Format and lint with Biome, or Prettier plus `typescript-eslint` with the
`strictTypeChecked` config. Either way `tsc --noEmit` runs in CI and warnings are
errors.
