# Progressive adoption

Move up a stage only when the current one is boringly green. `agent-kit init --stage N .` seeds what
the next stage needs; it never overwrites existing files. `agent-kit doctor .` shows the signals.

## Stage 0: describe and wrap (about 15 minutes, no new tools)

- `agent-kit init .`
- `.agent/gates` runs the commands the project **already** has (copy them from CI or the Makefile).
  Remove pack defaults the project does not use; mark wanted-but-missing tools optional (`name?:`).
- AGENTS.md: replace every `TODO(agent-kit)` with real commands, a short map and boundaries.
- Agents are told: done = `verify` passes + summary pasted.

**Exit criteria:** `.agent/bin/verify` passes (or fails only on known, listed issues), and
`check-agent-docs` has no errors.

## Stage 1: deterministic checks (an afternoon)

- `agent-kit init --stage 1 .` seeds language configs (ruff/mypy, golangci, clippy/rustfmt/deny,
  eslint/tsconfig/prettier) and a CI workflow that runs verify and uploads evidence.
- Adopt a formatter and a strict type checker. For legacy code, exclude modules by name and shrink
  the list over time instead of relaxing rules globally.
- Optional gates (`name?:`) become required once the tool is installed and passing.
- TODO placeholders in AGENTS.md now fail the docs gate.

**Exit criteria:** CI runs `.agent/bin/verify` on every PR; formatter, linter and type checker are
required gates; the docs gate passes.

## Stage 2: boundaries and evidence-rich tests (ongoing)

- Architecture rules: import-linter (Python), depguard + `internal/` (Go), crate graph + clippy
  `disallowed-*` (Rust), dependency-cruiser (TS). Start with "domain has no I/O" and "no cycles".
- Integration/E2E tests for the critical flows, using real dependencies (containers, temp DBs,
  `httptest`, Playwright). These are the tests agents cannot fake their way through.
- Feature map (`docs/feature-map.md`) for larger codebases; its paths are checked by a gate.
- Review `.agent/mistakes.md` monthly: every entry should point at code or a check, not prose.

**Exit criteria:** at least one architecture rule is a required gate, critical flows have
integration or E2E tests, and the mistake ledger has no prose-only fixes older than a month.

## Stage 3: runtime and formal verification (only where justified)

- Property-based tests (Hypothesis, `testing/quick` / rapid, proptest, fast-check) for parsers,
  serializers and anything with algebraic laws.
- Fuzzing (`go test -fuzz`, cargo-fuzz, atheris) for untrusted-input boundaries.
- Runtime invariants and contracts at service boundaries; mutation testing to check test strength.
- Formal methods (TLA+, model checking) only for concurrency or protocols where a bug is expensive.

Each of these is a gate in `.agent/gates` like any other, so its result lands in the evidence.
