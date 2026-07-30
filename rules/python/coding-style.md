---
paths:
  - "**/*.{py,pyi}"
  - "**/pyproject.toml"
---

# Python Coding Style

> Extends [common/coding-style.md](../common/coding-style.md) with
> Python-specific rules.

## Tooling

Ruff for both formatting and linting (`ruff format`, `ruff check --fix`). Mypy or
Pyright in strict mode. All three run in CI; warnings are errors.

Configure in `pyproject.toml`, never in scattered `setup.cfg`/`.flake8` files.

## Type hints

- Every function signature is annotated, including `-> None`.
- Built-in generics: `list[str]`, `dict[str, int]`, `X | None`. Not `List`,
  `Dict`, `Optional`.
- No bare `Any`. Use `object` when the type is genuinely unconstrained, or a
  `TypeVar` when it flows through.
- `# type: ignore[specific-code]` with the code, never bare — and only with a
  comment saying why.
- Annotate collection parameters with the abstract type you need
  (`Sequence[str]`, `Mapping[str, int]`, `Iterable[T]`) and return the concrete
  one.

## Naming

`snake_case` for functions, variables, and modules. `PascalCase` for classes.
`SCREAMING_SNAKE_CASE` for module constants. A single leading underscore marks
something private — respect it.

## Mutable defaults

Never a mutable default argument. The object is created once, at definition time,
and shared across every call:

```python
# WRONG — the same list is reused on every call
def add(item: str, target: list[str] = []) -> list[str]: ...

# RIGHT
def add(item: str, target: list[str] | None = None) -> list[str]:
    target = [] if target is None else target
```

## Data containers

`@dataclass(frozen=True, slots=True)` for internal value types. Pydantic for
anything crossing a boundary, where validation is the point. A bare `dict` passed
between functions is an undeclared schema — name it.

## Idioms

- f-strings for formatting. Never `%` or `.format()`.
- `pathlib.Path` for paths. Never `os.path` string manipulation.
- Comprehensions for transformation; a loop when there is a side effect. Never a
  comprehension for its side effects.
- Generators for large or streaming sequences — do not build a list you will
  iterate once.
- `enumerate` and `zip` instead of indexing with `range(len(x))`.
- Context managers for anything acquired and released. Never a bare
  `open()`/`close()` pair.
- `is`/`is not` only for `None`, `True`, `False`, and sentinels.

## Errors

- Raise a specific exception type; define a module-level base for the package.
- Never `except:` or `except Exception:` without re-raising. Catch the type you
  can handle.
- `raise NewError(...) from err` to preserve the chain.
- Never `pass` in an `except` block. If it is genuinely ignorable, use
  `contextlib.suppress(SpecificError)` so the intent is on the page.

## Imports

Absolute imports, at module top level, no wildcards. Nothing at module scope
beyond declarations — no I/O, no network, no config loading at import time.
