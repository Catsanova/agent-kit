# {{PROJECT_NAME}}

<!-- Budget: 150 lines, enforced by .agent/bin/check-agent-docs. Before adding a rule here, try to
     enforce it in code, types or a check instead: .agent/skills/push-lower/SKILL.md -->

TODO(agent-kit): one or two sentences on what this project is, who uses it, and what must never break.

## Commands

| Task | Command |
|---|---|
| Verify everything (required before "done") | `.agent/bin/verify` |
| Run a single gate | `.agent/bin/verify <gate>` (list them: `.agent/bin/verify --list`) |
| Is my evidence current? | `.agent/bin/verify --check` |
| Run a single test | TODO(agent-kit) |
| Run the app locally | TODO(agent-kit) |

## Map

TODO(agent-kit): 3 to 8 lines on where things live and where to start reading, for example
"src/api/ is the HTTP layer and only calls src/core/; src/core/ has no I/O". Backticked paths are
checked to exist. For a larger codebase, add docs/feature-map.md (.agent/skills/feature-map/SKILL.md).

## Boundaries

- Ask before: adding dependencies, changing public APIs, schemas or migrations, deleting tests, touching CI or secrets.
- Never edit by hand: lockfiles, generated code (TODO(agent-kit): list generated paths), `.agent/bin/`, `.agent/skills/`.
- TODO(agent-kit): invariants that no check enforces yet (each one is a candidate to push lower).

<!-- agent-kit:begin core/done -->
<!-- agent-kit:end core/done -->

<!-- agent-kit:begin core/playbooks -->
<!-- agent-kit:end core/playbooks -->
