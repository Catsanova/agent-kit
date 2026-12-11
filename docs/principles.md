# Principles: the trust hierarchy

Agents follow what is enforced and drift from what is merely written. So invest from the bottom up,
and treat every prose rule as a check you have not written yet.

| Layer | Strength | Cost per rule | Examples |
|---|---|---|---|
| 1. Code shape | mistake is impossible | design time | types that make illegal states unrepresentable, one wrapper per concern, private constructors, module boundaries, deleting bad patterns |
| 2. Static checks | fails in seconds, every time | minutes | formatter, linter, type checker, import/architecture rules, `forbid.rules` |
| 3. Tests + evidence | fails with a reason | hours | integration and E2E tests over unit tests of internals; evidence files over claims |
| 4. Runtime / formal | fails at the boundary | high | schema validation, invariants, property tests, fuzzing, model checking where justified |
| 5. Prose | might be read | seconds to write, forever to maintain | AGENTS.md, skills |

## Rules the kit is built on

1. **The codebase is the main prompt.** Agents copy what they see. Deleting the bad pattern from the
   repo beats any number of "don't do X" lines.
2. **Push mistakes down.** When an agent repeats a mistake, fix it at the lowest layer that can
   express it (skills/push-lower). Record it in `.agent/mistakes.md` so the pattern is visible.
3. **Done = evidence.** Agents prove completion with files a reviewer can check
   (`.agent/evidence/latest/`), tied to the exact tree by a fingerprint. Self-reports do not count.
4. **AGENTS.md is short, command-first and specific.** Commands, a map, boundaries. A line budget is
   enforced by a gate. Generic advice ("write clean code") is deleted on sight.
5. **One command to verify.** `.agent/bin/verify` runs the same gates locally, in CI and for every
   agent harness. Gate output is quiet on success and shows the failing log tail on failure, which
   suits agent context windows.
6. **Progressive.** Stage 0 takes minutes and adds no new tools. Each later stage is opt-in.
7. **Harness-agnostic.** Plain files and bash. Harness-specific wiring is a one-line stub or symlink.
