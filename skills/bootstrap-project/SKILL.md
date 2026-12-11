---
name: bootstrap-project
description: Adopt the agent kit in a repository, or move it to the next adoption stage. Use when asked to set up AGENTS.md, gates or verification for a project.
---

# Bootstrap a project with the agent kit

Outcome: a short, true AGENTS.md and a `.agent/bin/verify` that runs this project's real checks and
passes (or fails only for known, reported reasons). Do not add new tools or rules at stage 0.

## Steps

1. **Install.** From the kit checkout: `<kit>/bin/agent-kit init <repo>` (languages are detected;
   override with `--lang python,typescript`). Re-running is safe.
2. **Discover the real commands** before writing anything. Read, in this order: CI config
   (`.github/workflows/`, `.gitlab-ci.yml`), `Makefile`/`justfile`/`Taskfile.yml`, `package.json`
   scripts, `pyproject.toml`, `Cargo.toml`, `go.mod`, README "Development" sections.
   CI is the best evidence of what actually runs.
3. **Make `.agent/gates` true.** Replace the pack defaults with what the project really uses (same
   tools, same flags as CI). Delete gates for tools the project does not use; mark tools you think
   it should adopt as optional (`name?:`) rather than inventing config.
4. **Run `.agent/bin/verify`.** For each failing gate decide: wrong command (fix the gate) or the
   code genuinely fails (leave the gate, record it under "Known failures" in your report). Never
   change project code or tool config at this step.
5. **Fill AGENTS.md.** Replace every `TODO(agent-kit)`: a one-line description, the single-test and
   run commands (verified by running them), a 3-8 line map, and real boundaries. Keep each line
   factual and checkable. Do not restate what the language packs or gates already enforce.
6. **Check docs.** `.agent/bin/check-agent-docs` must report 0 errors.
7. **Report** with the verify skill: summary.txt, what you changed, known failures, and suggestions
   for stage 1 (missing formatter, type checker, CI not running verify, and so on).

## Moving up a stage

`agent-kit init --stage N <repo>` seeds the next stage's configs where absent (see the kit's
docs/adoption.md for each stage's exit criteria). When a seeded config conflicts with the project's
existing one, keep the project's and adopt the kit's rules one at a time, fixing violations as you go.
Turn optional gates (`name?:`) into required ones once the tool is installed and passing.
