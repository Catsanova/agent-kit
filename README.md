# agent-kit

A small, language-agnostic kit that makes AI coding agents (any harness) work inside deterministic
guardrails: one `verify` command that runs your real checks and leaves evidence, a short
command-first `AGENTS.md`, a cheap way to ban repeated mistakes, and thin per-language packs.

It follows a trust hierarchy: constrain agents with **code shape** first, then **static checks**,
then **tests that leave evidence**, then runtime checks, and only then **prose**. Prose (AGENTS.md,
skills) is the thin top layer. See [docs/principles.md](docs/principles.md).

## Quick start

```sh
git clone <your-remote>/agent-kit ~/code/agent-kit
~/code/agent-kit/bin/agent-kit init ~/code/my-project       # detects languages; stage 0
cd ~/code/my-project
$EDITOR AGENTS.md .agent/gates                               # fill TODO(agent-kit), make gates true
.agent/bin/verify                                            # runs gates, writes evidence
git add -A && git commit -m "Adopt agent-kit (stage 0)"
```

Later: `agent-kit init --stage 1 .` seeds lint/type configs and CI; `agent-kit sync ~/code/*`
refreshes managed files in every repo; `agent-kit doctor .` reports drift and stage signals.

## What a project gets

```
my-project/
├── AGENTS.md                 # project-owned, with agent-kit managed blocks inside
├── CLAUDE.md                 # stub: "@AGENTS.md" (harnesses that do not read AGENTS.md natively)
└── .agent/
    ├── gates                 # project-owned: the commands verify runs, in order
    ├── forbid.rules          # project-owned: banned patterns (repeated mistakes)
    ├── mistakes.md           # project-owned: ledger of repeated mistakes and where each was fixed
    ├── kit.lock              # kit version, packs and stage used by this repo
    ├── bin/                  # managed: verify, forbid, check-agent-docs
    ├── skills/               # managed: verify, push-lower, feature-map, bootstrap-project
    └── evidence/             # gitignored: latest/summary.txt, summary.json, <gate>.log, history.tsv
```

Managed files are overwritten by `sync`; project-owned files are created once and never touched again.

## Layout of this repository

```
agent-kit/
├── bin/agent-kit             # init | sync | doctor | packs | version
├── core/
│   ├── bin/                  # scripts installed into .agent/bin/ (bash, no dependencies besides git)
│   ├── templates/            # AGENTS.md, CLAUDE.md, gates, forbid.rules, mistakes.md (seeded once)
│   ├── blocks/               # managed AGENTS.md blocks (done = evidence, playbooks)
│   └── ci/                   # CI workflow seeded at stage 1
├── languages/<pack>/         # python, go, rust, typescript
│   ├── pack.conf             # name, marker files for detection
│   ├── gates                 # default gates appended to .agent/gates
│   ├── AGENTS.block.md       # managed AGENTS.md block (≤ 10 lines)
│   ├── forbid.rules          # optional starter rules
│   ├── configs/              # tool configs seeded at stage 1 (never overwritten)
│   └── README.md             # tools, checks, verify commands, codebase-shape advice
├── skills/<name>/SKILL.md    # playbooks installed into .agent/skills/
├── docs/                     # principles, adoption stages, usage, verification, maintenance
├── tests/selftest.sh         # installs the kit into throwaway repos and asserts behaviour
└── .agent/ + AGENTS.md       # the kit verifies itself with its own tooling
```

## Docs

- [docs/principles.md](docs/principles.md): the trust hierarchy and why prose comes last
- [docs/adoption.md](docs/adoption.md): stages 0 to 3, with exit criteria
- [docs/usage.md](docs/usage.md): new and existing projects, syncing many repos, harness wiring
- [docs/verification.md](docs/verification.md): what "done = evidence" means and how it is checked
- [docs/maintenance.md](docs/maintenance.md): evolving the kit without bloat
- Language packs: [python](languages/python/README.md), [go](languages/go/README.md),
  [rust](languages/rust/README.md), [typescript](languages/typescript/README.md)

## Requirements and assumptions

- bash 3.2+ (macOS default works), git, and POSIX tools. No Python/Node needed for the core.
- Windows: run from Git Bash or WSL. If you unpack the tarball (rather than clone), run
  `git config core.fileMode false` so Windows' lack of an executable bit does not show every script
  as modified. `.gitattributes` keeps scripts on LF endings.
- Projects are git repositories (evidence fingerprints and `forbid` use git).
- Language packs assume the usual toolchain for that language; missing optional tools are skipped
  visibly, missing required ones fail with a hint.
