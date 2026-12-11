---
name: verify
description: Verify a change and report it with evidence. Use before saying a task is done, when asked "does it work?", or when writing a final report.
---

# Verify and report with evidence

The goal is a report a reviewer can check without trusting you. Self-reports ("I ran the tests,
they pass") are not evidence; the files under `.agent/evidence/latest/` are.

## Steps

1. **Prove the change is tested.** For each behaviour you changed, find or write a test that fails
   without your change. Run it before and after if you are unsure:
   `git stash && <single-test command>; git stash pop && <single-test command>`.
   If a test is impractical (UI tweak, ops script), run the real thing and keep the exact command and output.
2. **Iterate on one gate at a time.** `.agent/bin/verify <gate>` is fast; read the log it points to
   on failure (`.agent/evidence/latest/<gate>.log`) rather than re-running with more output.
3. **Run the full suite on the final tree.** `.agent/bin/verify`, then `.agent/bin/verify --check`
   must print `fresh`. Any edit after that makes the evidence stale: run verify again.
4. **Never weaken a gate.** Do not skip or delete tests, loosen configs, add ignores or edit
   `.agent/gates` to get green. If a gate is wrong or flaky, stop and report it.
5. **Write the report** using the template below.

## Report template

```
## Result
<one or two sentences: what changed and why>

## Evidence
<paste .agent/evidence/latest/summary.txt verbatim>

Tests covering the change:
- <test id>: fails before, passes after   (or: recorded run, command + output below)

## Not verified
- <anything you could not check, and why>   (write "Nothing" if so)
```

## When verify cannot pass

- A gate fails on code you did not touch: run `git stash && .agent/bin/verify <gate>` to confirm it
  failed before your change, then report it under "Not verified" with that evidence.
- A tool is missing (exit 127): report it; do not remove the gate.
- Flaky test: re-run that gate once. If it flips, report the test name and both outcomes.
