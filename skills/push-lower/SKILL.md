---
name: push-lower
description: Turn a repeated agent mistake into a code or check fix instead of a prose rule. Use when the same mistake happens twice, or before adding any rule to AGENTS.md.
---

# Repeated mistake: push it lower

Prose rules are the weakest layer: agents skim them and they rot. Each time a mistake repeats,
fix it at the lowest layer that can make it impossible or automatically detected.

## The ladder (try in order; stop at the first that works)

| # | Layer | Make the mistake... | Examples |
|---|---|---|---|
| 1 | Code shape | impossible | delete the bad pattern everywhere; a type/newtype/enum that cannot hold the bad value; a single wrapper that is the only way to do the thing; private constructors |
| 2 | Static check | fail fast and loud | linter rule or ban list (ruff `banned-api`, golangci `forbidigo`/`depguard`, clippy `disallowed-methods`, ESLint `no-restricted-imports`); architecture rules; `.agent/forbid.rules` as a last resort |
| 3 | Test | fail in CI with a reason | an integration test of the behaviour; a snapshot/contract test; a test that asserts an invariant over the whole codebase |
| 4 | Runtime | fail at the boundary | schema validation, assertions on invariants, startup config checks |
| 5 | Prose | be less likely | one line in AGENTS.md or a skill, stating what to do instead. Only for judgment calls. |

## Steps

1. **Confirm it is a repeat.** Check `.agent/mistakes.md`. One occurrence is noise; fix the instance.
2. **Name the mistake precisely** as a pattern: "calls `requests.get` without a timeout", not "bad HTTP".
3. **Walk the ladder.** For each layer, ask: can this layer express the rule without many false
   positives? Pick the lowest that can. Prefer a native linter rule over `forbid.rules` (it
   understands syntax and imports); use `forbid.rules` when no linter covers it.
4. **Fix existing violations** in the same change so the new check starts green. If there are too
   many, scope the check to new code (paths) and record the remainder in the ledger.
5. **Write the failure message for an agent:** what to do instead, in one line. The message is the
   instruction; it shows up exactly when needed.
6. **Prove the check works:** introduce the mistake once, show the gate failing, then revert.
7. **Record it** in `.agent/mistakes.md`: date, mistake, layer and file where it is now enforced.
8. **Delete prose** that the new check makes redundant (AGENTS.md lines, skill paragraphs).

## Adding a forbid rule

```
[http-timeout]
pattern: requests\.(get|post|put|delete)\(
paths: src/**/*.py
except: src/http_client.py
why: Use http_client.get/post; it sets timeouts and retries.
```

Then: `.agent/bin/forbid` (fails on violations), fix them, `.agent/bin/verify forbid`.

## Only prose will do

Some rules are judgment ("prefer composition here", "ask before changing the public API"). Then add
at most one line to AGENTS.md, phrased as an action, and note in the ledger why it could not go lower.
If AGENTS.md is near its line budget, delete a stale line first.
