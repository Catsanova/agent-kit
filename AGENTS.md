# agent-kit

A personal, harness-agnostic kit that installs agent guardrails (verify gates with evidence,
a short AGENTS.md, forbid rules, skills, language packs) into other repositories.

## Commands

| Task | Command |
|---|---|
| Verify everything (required before "done") | `.agent/bin/verify` |
| One selftest scenario | `tests/selftest.sh core` (also: multi, python, go, rust, typescript) |
| Try the CLI on a scratch repo | `bin/agent-kit init --dry-run /tmp/some-repo` |

## Map

- `bin/agent-kit` is the CLI; `core/bin/` holds the scripts it installs into projects' .agent/bin/.
- `core/templates/` are seeded once (project-owned after); `core/blocks/` and `skills/` are managed.
- `languages/<pack>/` holds one pack each; see `docs/maintenance.md` for how to add one.

## Boundaries

- Core scripts stay bash 3.2 compatible (macOS): no associative arrays, `mapfile`, `${x,,}`, GNU-only flags.
- Never change which files are managed vs project-owned without a major version bump and CHANGELOG entry.
- Every behaviour change gets a selftest assertion. Language blocks stay at most 10 lines (a gate checks).

## Done means evidence

`.agent/bin/verify` passes, `.agent/bin/verify --check` prints fresh, and the report pastes
`.agent/evidence/latest/summary.txt`.
