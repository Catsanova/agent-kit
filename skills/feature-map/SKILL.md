---
name: feature-map
description: Create or update docs/feature-map.md, an index from user-visible features to code, tests and gates. Use on a codebase too large to explore each session, or when asked where a feature lives.
---

# Feature map

A feature map tells an agent where a feature lives, how to verify it and what not to break, in
one lookup instead of a repo-wide search. It is only useful while it is true, so every path in it is
checked by `.agent/bin/check-agent-docs` (a gate), and it stays short.

## When to create one

- More than roughly 10 features or 50k lines, or agents keep editing the wrong module.
- Skip it for small repos; the Map section in AGENTS.md is enough.

## Steps

1. **List features from the outside in:** routes, CLI commands, UI pages, jobs, public API functions.
   Find them from entry points, not by reading every file:
   - routes: grep for the router (`@app.get`, `router.`, `http.HandleFunc`, `Router::new`)
   - CLI: the argument parser setup; jobs: the scheduler or queue registration
2. **For each feature, record** entry point, core modules, tests, the gate or test command that
   proves it works, and any invariant. Use the template below. Backtick real paths only.
3. **Keep each row to one line.** Link to deeper docs instead of explaining.
4. **Check it:** `.agent/bin/check-agent-docs docs/feature-map.md` (fails on missing paths).
5. **Point to it** from the Map section of AGENTS.md (one line).
6. **Update it in the same change** whenever you add, move or delete a feature's files. The path
   check catches moves and deletes; additions are on you.

## Template (`docs/feature-map.md`)

```markdown
# Feature map

Checked by `.agent/bin/check-agent-docs`. One row per user-visible feature.

| Feature | Entry point | Core | Tests | Verify | Invariants |
|---|---|---|---|---|---|
| Sign-up | `src/api/signup.py` | `src/users/` | `tests/test_signup.py` | `pytest tests/test_signup.py` | email unique; password never logged |
| Export CSV | `src/cli/export.py` | `src/reports/csv.py` | `tests/test_export.py` | `pytest -k export` | columns stable (consumers parse them) |
```

An invariant that keeps appearing here is a candidate for a test or type: see `.agent/skills/push-lower/SKILL.md`.
