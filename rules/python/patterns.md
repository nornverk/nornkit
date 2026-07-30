---
paths:
  - "**/*.{py,pyi}"
---

# Python Patterns

> Extends [common/patterns.md](../common/patterns.md) with Python-specific rules.

## Protocols over base classes

Define collaborator contracts as `typing.Protocol`. Structural typing means
implementations need no import of the interface and test doubles need no
inheritance:

```python
class Clock(Protocol):
    def now(self) -> datetime: ...

def is_expired(token: Token, clock: Clock) -> bool:
    return token.expires_at <= clock.now()
```

Reserve ABCs for cases needing shared implementation, and inheritance for a
genuine is-a relationship.

## Validate at the boundary

Pydantic models at the edges — HTTP handlers, queue consumers, config loading,
file parsing. Convert to frozen dataclasses for internal use if the domain should
not depend on the validation library.

Never trust a `dict[str, Any]` from `json.loads` past the function that parsed it.

## Exhaustiveness

Pair `enum.Enum` or `Literal` unions with `match` and `typing.assert_never` in the
fallback branch, so adding a variant becomes a type error rather than a silent
fallthrough:

```python
case _ as unreachable:
    assert_never(unreachable)
```

## Context managers

Write a `@contextmanager` for any acquire/release pair — locks, transactions,
temporary state, timing spans. It guarantees cleanup on the exception path, which
a manual `try`/`finally` at each call site will eventually miss.

## Async

- Never call a blocking function inside a coroutine. Use
  `asyncio.to_thread` for unavoidable blocking work.
- `asyncio.TaskGroup` over bare `create_task` — it propagates errors and cancels
  siblings. A task held only by a local variable can be garbage collected mid-flight.
- Do not mix sync and async versions of the same API in one module.

## Avoid

- Module-level mutable state. Pass it in.
- `hasattr`/`getattr` dispatch where a `Protocol` or dict of handlers would do.
- Metaclasses and `__getattr__` magic in application code — the readability cost
  lands on whoever debugs it.
- `*args, **kwargs` passthrough that erases the real signature.
- Inheriting from `dict`, `list`, or `str`. Compose instead.
- `copy.deepcopy` as a substitute for understanding ownership.
