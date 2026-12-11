# Python pack

Install with `agent-kit init --lang python`. Configs below are copied at `--stage 1` if absent.

## Tools

| Concern | Default | Alternatives |
|---|---|---|
| Format | `ruff format` | black |
| Lint | `ruff check` (config: `ruff.toml`) | |
| Types | `mypy --strict` (config: `mypy.ini`) | pyright / basedpyright (`typeCheckingMode = "strict"`), ty |
| Architecture | import-linter (`.importlinter`) | tach |
| Tests | pytest | |
| Env / deps | uv | poetry, pip-tools |

With uv, prefix gates with `uv run` (`format: uv run ruff format --check .`) so they use the locked
environment, not whatever is on PATH. If you keep config in `pyproject.toml` instead, move the
tables under `[tool.ruff]` / `[tool.mypy]` and delete the standalone files.

## Gates (`gates`)

```
format: ruff format --check .
lint: ruff check .
typecheck: mypy .
imports?: lint-imports
test: pytest -q
```

Useful variants: `pytest -q -x --ff` for a fast local loop, `pytest -q -m "not slow"` for a
quick gate plus `test-slow: pytest -q -m slow` as a separate gate, `pytest --cov=myproject
--cov-fail-under=80` once coverage is meaningful.

## High-leverage deterministic checks

- **mypy strict on new code**: the single biggest constraint on agents in Python. For legacy code,
  exclude modules by name in `mypy.ini` and shrink the list; do not relax globally.
- **ruff `ANN` + `PGH`**: annotations required, no blanket `# type: ignore` / `# noqa`.
- **`banned-api`** (ruff `TID251`): the Python equivalent of `forbid`, with import awareness. Ban
  `requests` in favour of your wrapper, `datetime.now` without tz, `pickle`, and so on.
- **import-linter layers / forbidden contracts**: keep the domain free of I/O and stop upward imports.
- **`T20` / `BLE` / `ERA`**: no print debugging, no `except Exception: pass`, no commented-out code.

## Codebase shape that helps agents

- `src/` layout (`src/<pkg>/`) so tests import the installed package, not the working directory.
- One obvious place per concern: `domain/` (pure types and rules), `services/` (use cases),
  `adapters/` or `infra/` (DB, HTTP, files), `api/` or `cli/` (entry points).
- Make illegal states unrepresentable: `@dataclass(frozen=True, slots=True)`, `NewType` for IDs
  (`UserId = NewType("UserId", int)`), `Literal`/`Enum` for states, `assert_never` in match arms.
- Return result types or raise specific exceptions; never return `None` for "failed".
- Keep `__init__.py` empty or a deliberate public API (`__all__`); agents copy what they see exported.
- Fixtures in `tests/conftest.py`, integration tests that hit a real DB (testcontainers or a
  sqlite/duckdb file) over mocks of your own code.
