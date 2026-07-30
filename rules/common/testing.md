# Testing

## What to test

Test behaviour through the public surface. A test that reaches into internals
locks in the implementation and has to be rewritten during every refactor.

Cover, in order: the expected path, the boundaries (empty, one, many, maximum),
and the error paths. An untested error path is an untested feature.

## Structure

- One reason to fail per test. When it goes red, the name should tell you what
  broke without opening the body.
- Name tests after the behaviour and condition, not the function under test:
  `rejects a transfer when the balance is short`.
- Arrange, act, assert — visibly separated, in that order.
- No branching in tests. A conditional means it should be two tests, or a
  parameterised case.

## Isolation

- Tests do not depend on execution order and do not share mutable state.
- Unit tests touch no network, no clock, no filesystem, no random source. Inject
  those and control them.
- Mock what you do not own — third-party clients and external services. Do not
  mock your own domain types; construct them.
- Each test creates the data it needs. Shared fixtures that accrete fields become
  a second, undocumented schema.

## Failure discipline

Watch a new test fail before you make it pass. A test that has never been red
proves nothing.

Fix or delete flaky tests. A suite people rerun until it goes green provides no
signal. Never mark a test as skipped to unblock a merge without an issue
recording why.

## Coverage

Coverage finds untested code; it does not indicate tested code. Use it to spot
gaps, never as a target to hit. Assertions matter, not executed lines.

## Regressions

Every bug fix lands with a test that fails before the fix and passes after. That
is what makes the fix permanent.
