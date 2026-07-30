# Coding Style

Language-specific rules extend this file. Where an idiom conflicts, the language
rule wins.

## Match the surrounding code

Read the neighbouring code before adding to it. Match its naming, comment
density, error handling, and file organisation. A change that is locally
consistent is worth more than one that is globally "correct".

## Naming

- Names state what a thing is or does, not how it is implemented.
- No abbreviations beyond established domain terms.
- Booleans read as assertions: `isReady`, `hasQuota`, not `flag` or `status`.
- A function name containing "and" is two functions.

## Functions

- One reason to exist per function. If you cannot name it without listing steps,
  split it.
- Return early. Guard clauses beat nested conditionals.
- Prefer parameters over reaching for module or global state.

## Mutation

Default to producing new values rather than mutating shared state — hidden
mutation is the most common source of action-at-a-distance bugs. Mutate freely
within a function's own locals. Do not mutate arguments, shared structures, or
anything a caller still holds a reference to.

Some languages make in-place mutation the idiom. Those override this default and
say so explicitly.

## Errors

- Fail loudly at the boundary; never swallow an error to keep going.
- Errors carry enough context to act on: what was attempted, with what input.
- Do not catch what you cannot handle. Let it propagate.
- Never use an error path for expected control flow.

## Comments

Comment the _why_, not the _what_. If a comment restates the code, delete one of
them. Do leave a comment where the code is surprising: a workaround, an ordering
constraint, a non-obvious performance choice.

Do not leave commented-out code. Delete it; version control remembers.

## Files

Prefer many cohesive files over few large ones. A file that has grown past
roughly 400 lines usually contains two things that want separating. Treat that
as a prompt to look, not a hard limit.
