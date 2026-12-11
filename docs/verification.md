# Done = evidence

An agent saying "all tests pass" is a claim. The kit turns it into something checkable.

## What `.agent/bin/verify` produces

```
.agent/evidence/
├── latest/
│   ├── summary.txt      # paste this into the final report
│   ├── summary.json     # machine-readable: result, scope, fingerprint, per-gate status/exit/time
│   └── <gate>.log       # full output of each gate
└── history.tsv          # one line per run: time, result, scope, fingerprint, seconds
```

Example `summary.txt`:

```
verify: PASS  scope=full  5 gates  14s  2026-12-11T23:00:02Z
tree: 3f9a1c0d2b7e  head=8c1e4a9f03d2  dirty=true
PASS  agent-docs      0s  .agent/bin/check-agent-docs
PASS  forbid          0s  .agent/bin/forbid
PASS  format          1s  ruff format --check .
PASS  lint            1s  ruff check .
PASS  test           12s  pytest -q
```

- **scope** is `full` only when every gate ran. Running a subset (`verify lint`) or stopping early
  (`--fail-fast`) records `partial`.
- **tree** is a fingerprint of HEAD + uncommitted diff + untracked, non-ignored files. Any edit after
  verify changes it.
- **SKIP** marks an optional gate whose tool is not installed. It is visible in the evidence, so a
  reviewer can see what was not checked.

## Checking evidence

`.agent/bin/verify --check` exits 0 and prints `fresh` only when the latest run was full, passed, and
matches the current tree. Otherwise it prints `stale`, `partial`, `failing` or `no evidence` and
exits 1. Use it:

- as the last step of an agent's task (the AGENTS.md done block requires it);
- in a harness "stop" hook, if your harness has one, to refuse to end a turn without fresh evidence;
- in review: check out the branch and run it, or compare the summary's fingerprint.

## What evidence does not prove

Gates prove the gates passed. They do not prove the change is tested. That is why the done block
also asks for the name of a test that fails without the change (or a recorded run) and an explicit
"Not verified" list. Strengthen this over time with coverage gates on changed lines, mutation
testing, or E2E traces kept as artifacts.
