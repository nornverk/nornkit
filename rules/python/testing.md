---
paths:
  - "**/test_*.py"
  - "**/*_test.py"
  - "**/conftest.py"
---

# Python Testing

> Extends [common/testing.md](../common/testing.md) with Python-specific rules.

## Framework

Pytest. Plain `assert` — pytest rewrites it into a useful failure message, so
`unittest` assertion methods add nothing.

Tests live in `tests/`, mirroring the package layout, named `test_<module>.py`.

## Structure

Plain functions, not `unittest.TestCase` classes. Group with a class only when a
set of tests shares fixtures, and then without inheritance.

```python
def test_rejects_transfer_when_balance_is_short() -> None:
    account = Account(balance=Money(50))
    with pytest.raises(InsufficientFunds):
        account.withdraw(Money(100))
```

Test functions are annotated `-> None` and are type-checked with the rest of the
codebase.

## Parametrize

Table-driven cases go through `@pytest.mark.parametrize`, not a loop inside one
test — each case reports and fails independently:

```python
@pytest.mark.parametrize(
    ("header", "expected"),
    [("120", 120), ("0", 0), ("", None), ("-1", None)],
)
def test_parses_retry_after(header: str, expected: int | None) -> None:
    assert parse_retry_after(header) == expected
```

Use `ids=` when the parameter values do not produce a readable test name.

## Fixtures

- Fixtures for setup, `yield` for teardown. Never module-level shared state.
- Narrowest scope that works. `scope="session"` on anything mutable leaks between
  tests.
- `tmp_path` for filesystem work, `monkeypatch` for env vars and attributes — both
  undo themselves. Never mutate `os.environ` directly.
- Keep fixtures in `conftest.py` at the narrowest directory that needs them.

## Exceptions

```python
with pytest.raises(ValidationError, match="expires_at"):
    Token.model_validate(payload)
```

Always assert the specific type, and `match=` when the message carries meaning. A
bare `pytest.raises(Exception)` passes on an unrelated failure.

## Isolation

- No network in unit tests. Inject the client, or intercept with `respx`/
  `responses`. A test that reaches the internet fails on a plane.
- Freeze time with `freezegun` or an injected clock. Never `time.sleep` to wait.
- `unittest.mock.patch` targets where a name is *used*, not where it is defined.
  Prefer dependency injection so patching is unnecessary.

## Async

`pytest-asyncio` with `asyncio_mode = "auto"` in `pyproject.toml`. An unawaited
coroutine in a test is a silent pass — a `RuntimeWarning`, not a failure. Set
`filterwarnings = ["error"]` so it becomes one.
