## Python

- Gates: ruff format, ruff check, mypy (strict), import-linter, pytest. Fix code, not config.
- New code is fully typed. No `Any`, no `cast()` to silence errors, no bare `# type: ignore`
  (write `# type: ignore[code]  # reason`).
- Model data with frozen dataclasses or pydantic models at the edges, and `Enum` or `Literal` for
  closed sets. Do not pass dicts or bare strings between modules.
- Parse and validate input at the boundary (API, CLI, file); pass typed objects inward.
- Tests exercise public entry points with real collaborators; fake only network, clock and randomness.
- Add dependencies with the project's package manager; never hand-edit lockfiles.
