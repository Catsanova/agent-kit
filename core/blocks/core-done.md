## Done means evidence

A task is done only when all of these are true. "Tests pass" in prose is not evidence.
1. `.agent/bin/verify` exits 0 on the final tree and `.agent/bin/verify --check` prints `fresh`.
2. Your final message pastes `.agent/evidence/latest/summary.txt`.
3. Each behaviour change is covered by a test that fails without the change (name it), or, when a test
   is impractical, by a recorded run: the exact command and its output.
4. Anything you could not verify is listed under "Not verified" with the reason.

Never weaken a gate to get green: no deleting or skipping tests, loosening lint or type settings,
blanket ignores, or editing `.agent/gates` or `.agent/forbid.rules`, unless the task is about them.
If a gate looks wrong, stop and say so.
