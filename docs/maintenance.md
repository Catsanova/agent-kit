# Maintaining the kit without bloat

The kit is a product with one user: you. Its value comes from being small enough to trust.

## Budgets (enforced or checked during review)

| Item | Budget |
|---|---|
| AGENTS.md template + managed blocks in a project | ≤ 60 lines before the project adds anything (projects get 150 total) |
| Language block (`AGENTS.block.md`) | ≤ 10 lines |
| Each skill | ≤ ~80 lines; one job per skill |
| Core scripts | bash + git only; each script readable top to bottom in one sitting |
| Number of skills | grow only with evidence of reuse in 2+ repos |

## Where a change belongs

1. **Something one project learned**: stays in that project (its gates, forbid rules, AGENTS.md).
2. **The same lesson in two or more projects**: promote it to the kit, at the lowest layer:
   a pack config rule before a pack `forbid.rules` entry, before a line in `AGENTS.block.md`.
3. **A new language**: copy the smallest existing pack, fill `pack.conf`, `gates`,
   `AGENTS.block.md`, `README.md`; add `configs/` only for configs you actually use; add a
   selftest scenario.

## Rules for changing the kit

- **Every change runs the selftest**: `.agent/bin/verify` in this repo runs shellcheck and
  `tests/selftest.sh`. Add a selftest assertion for every behaviour change.
- **Delete as often as you add.** Each release, look for: block lines a check now enforces, skills
  nobody followed, configs no project uses (`agent-kit doctor` across repos shows which are absent),
  gates that are always skipped.
- **Never break project-owned files.** Changes to templates only affect new projects. If an
  existing project needs a template change, describe it in the CHANGELOG as a manual step.
- **Version honestly.** `VERSION` uses semver: patch for fixes, minor for new behaviour, major
  when a sync would change what projects must do (a new required gate, a renamed script).
  Record each release in `CHANGELOG.md`; `sync` shows old -> new version per repo.
- **Keep managed/project ownership stable.** Moving a file from project-owned to managed is a
  breaking change.
- **Prefer scripts over prose.** If a skill step can be a deterministic command, make it one and
  shorten the skill.

## Quarterly review (30 minutes)

1. `agent-kit doctor` across repos: stale kit versions, drifted managed files, projects stuck at stage 0.
2. Read the `.agent/mistakes.md` ledgers: anything that repeats across repos is a kit candidate;
   anything fixed only in prose is a candidate to push lower.
3. Check tool versions in packs (linters move fast: new rules, renamed options, config format
   changes such as golangci-lint v2 or ESLint flat config) and run the selftest with current tools.
4. Cut: one thing removed for every thing added is a healthy ratio.
