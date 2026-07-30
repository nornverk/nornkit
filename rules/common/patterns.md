# Patterns

## Build for the requirement in front of you

Do not add abstraction, configuration, or extension points for a need that has
not arrived. Speculative generality is harder to remove than to add.

Extract an abstraction on the third occurrence, not the first. Two similar call
sites are a coincidence; three are a pattern. Duplication is cheaper than the
wrong abstraction.

## Dependencies point inward

Domain logic does not import transport, storage, or framework code. Pass
collaborators in rather than constructing them inside — a function that builds
its own database client cannot be tested or reused.

## Validate at the boundary

Parse and validate untrusted input once, where it enters the system, into a type
the rest of the code can trust. Do not re-check the same value at every layer,
and do not pass unvalidated shapes inward.

## Make invalid states unrepresentable

Prefer a shape where a bad combination cannot be constructed over one where it is
merely checked. A tagged union of the three states a request can be in beats
three independent optional fields that allow eight.

## Composition over inheritance

Reach for functions and interfaces before class hierarchies. Inheritance couples
subclasses to a superclass's internals and is hard to unpick later.

## Concurrency

Shared mutable state needs an owner. Prefer passing values between tasks over
locking around a structure several tasks touch. If you must lock, document the
ordering.

## Avoid

- Singletons and ambient global state that hide a dependency.
- Manager, Helper, and Util modules — names that describe nothing accrete
  everything. Name the responsibility instead.
- Boolean parameters that select behaviour. Two named functions are clearer.
- Catching a broad error type to convert it into a default value.
- Reformatting or restructuring code unrelated to the change you are making.
