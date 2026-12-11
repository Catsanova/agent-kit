# Using the kit

## New project

```sh
mkdir my-app && cd my-app && git init
# create the language skeleton first (pyproject.toml, go.mod, Cargo.toml, package.json) so packs are detected
~/code/agent-kit/bin/agent-kit init --stage 1 .
```

A new project can start at stage 1: there is no legacy code to fight. Fill AGENTS.md, install the
tools the gates name, run `.agent/bin/verify`, commit.

## Existing project

1. `agent-kit init --dry-run .` to see what would be written. Nothing is overwritten; an existing
   AGENTS.md keeps its content and gets the managed blocks appended.
2. `agent-kit init .` (stage 0).
3. Make `.agent/gates` match what CI really runs. This is the most important step: the gates must be
   true before anything else.
4. Fill the `TODO(agent-kit)` lines in AGENTS.md. Move anything useful from the old AGENTS.md or
   CLAUDE.md into it and cut the rest; a long CLAUDE.md becomes the stub.
5. `.agent/bin/verify`, commit. Or hand steps 3 to 5 to an agent:
   "Follow .agent/skills/bootstrap-project/SKILL.md."

Adding a language later: `agent-kit init --lang rust .` appends that pack's gates, rules and block.

## Day to day

- Agents (and you) run `.agent/bin/verify` before calling work done and paste `summary.txt`.
- When an agent repeats a mistake, follow `.agent/skills/push-lower/SKILL.md`: a type, a lint
  rule or a `forbid.rules` entry, and a ledger line in `.agent/mistakes.md`.
- Gate tweaks are normal commits to `.agent/gates`. Review them like code: a gate removed to get
  green is a red flag.

## Keeping many repos in sync

The kit is **vendored** into each project (plain files committed in the repo) and refreshed by
`sync`. Every harness, CI runner and teammate sees the files without extra setup, and upgrades are
an explicit, reviewable diff.

```sh
cd ~/code/agent-kit && git pull
bin/agent-kit sync --dry-run ~/code/*/      # what would change, per repo
bin/agent-kit sync ~/code/*/                # repos without .agent/kit.lock are skipped
for r in ~/code/*/; do (cd "$r" && [ -f .agent/kit.lock ] && .agent/bin/verify >/dev/null && echo "ok   $r" || echo "FAIL $r"); done
```

Then commit per repo ("agent-kit sync 0.2.0"). `sync` only touches managed files and blocks, and
prints `suggest:` lines when a pack gained a gate the project does not have (gates are
project-owned, so it never adds them itself).

Alternatives, if vendoring does not suit:

- **Git submodule**: `git submodule add <kit-url> .agent/kit`, then
  `.agent/kit/bin/agent-kit sync .` after `git submodule update --remote`. Pins the kit version
  per repo, at the cost of submodule friction. Still run sync: projects use the copies in `.agent/bin`.
- **CI drift check**: add `agent-kit doctor .` to a scheduled job that checks out the kit, to flag
  repos whose managed files differ from the kit.

## Harness wiring

All harnesses get the same instructions from AGENTS.md. Wiring per tool is one line at most:

| Harness | What to do |
|---|---|
| Reads AGENTS.md natively (Codex, Cursor, Copilot agent, Gemini CLI, Aider via config, many others) | nothing |
| Claude Code | `CLAUDE.md` stub (`@AGENTS.md`) is installed; optionally `ln -s ../.agent/skills .claude/skills` for skill discovery |
| Tools with their own rules file | a one-line file pointing at AGENTS.md, like the CLAUDE.md stub |
| Harness with stop/after-edit hooks | run `.agent/bin/verify --check` (stop) or `.agent/bin/verify format lint` (after edit) |

Skill files use the common `SKILL.md` format (YAML `name`/`description` + markdown), and AGENTS.md
lists them, so harnesses without skill support still find them.

## Customising per project

- Project-specific rules go in AGENTS.md outside managed blocks, `.agent/gates` and
  `.agent/forbid.rules`. Never edit `.agent/bin/` or `.agent/skills/` in a project: change the kit.
- Line budget: `AGENT_DOCS_MAX_LINES=200` in the gate command if a project really needs it.
- A project that needs a different `verify` behaviour should first ask whether the kit should change
  for everyone. If not, add a project script and call it from a gate.
