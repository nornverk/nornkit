---
paths:
  - "**/*.{ts,tsx,mts,cts}"
---

# TypeScript Patterns

> Extends [common/patterns.md](../common/patterns.md) with TypeScript-specific
> rules.

## Parse at the boundary

Validate untrusted input with a schema library (Zod, Valibot, ArkType) and derive
the type from the schema. Never hand-write an interface and assert that incoming
JSON matches it — the assertion is a lie the compiler cannot check.

```ts
const User = z.object({ id: z.string().uuid(), email: z.string().email() });
type User = z.infer<typeof User>;

export async function loadUser(res: Response): Promise<User> {
  return User.parse(await res.json());
}
```

`fetch().json()` returns `any`. Everything downstream of an unvalidated `json()`
call is untyped in practice.

## Branded types for identifiers

`string` identifiers are interchangeable at the type level, so a `UserId` will
silently pass where an `OrderId` is expected. Brand them:

```ts
type UserId = string & { readonly __brand: "UserId" };
```

## Functions over classes

Use a class when you have genuine encapsulated state with invariants to protect.
Otherwise export functions and pass dependencies as an options object. Classes
that hold no state are namespaces with extra ceremony.

## Errors

- Throw `Error` or a subclass, never a string or object literal.
- Set `cause` when re-throwing so the original is not lost:
  `throw new ConfigError("bad port", { cause: err })`.
- In a `catch`, the binding is `unknown`. Narrow with `instanceof` before use.
- For expected, recoverable outcomes, return a result union rather than throwing.
  Reserve exceptions for the unexpected.

## Immutability

- `readonly` on properties and `ReadonlyArray<T>` on parameters you do not mutate.
  It documents intent and the compiler enforces it.
- `as const` on literal configuration and lookup tables.
- Prefer `toSorted`, `toReversed`, and spread over the mutating array methods.

## Prefer the type system over runtime checks

`satisfies` validates a literal against a type without widening it. A
`Record<Key, Handler>` keyed by a union catches a missing case at compile time
where a `switch` with a `default` hides it.

## Avoid

- `enum` — use a union of string literals, or `as const` objects. TypeScript
  enums have runtime output and surprising numeric behaviour.
- Namespaces. Use modules.
- Optional function parameters where an options object would read better.
- `Function`, `object`, and `{}` as types. Say what you mean.
- Deep generic gymnastics in application code. If a type needs a comment to
  explain it, simplify the design instead.
