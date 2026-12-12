#!/usr/bin/env bash
# selftest: install the kit into throwaway projects and assert it behaves.
#
#   tests/selftest.sh                 core scenarios + every language whose toolchain is installed
#   tests/selftest.sh core python     only the named scenarios (core, python, go, rust, typescript)
#
# Language scenarios are skipped (not failed) when their toolchain is missing; the summary says so.
# The typescript scenario runs `npm install` and needs network access to the npm registry.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AK="$KIT/bin/agent-kit"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
PASSES=0; FAILS=0; SKIPS=()

ok()   { PASSES=$((PASSES + 1)); printf '  ok    %s\n' "$*"; }
bad()  { FAILS=$((FAILS + 1));   printf '  FAIL  %s\n' "$*"; }
check() { local desc="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$desc"; else bad "$desc"; fi; }
check_not() { local desc="$1"; shift; if "$@" >/dev/null 2>&1; then bad "$desc"; else ok "$desc"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }

new_repo() { # new_repo NAME -> prints path
  local d="$WORK/$1"; mkdir -p "$d"
  git -C "$d" init -q -b main
  git -C "$d" config user.email selftest@example.invalid
  git -C "$d" config user.name selftest
  printf '%s' "$d"
}

fill_agents_md() { # replace TODO(agent-kit) lines so stage >= 1 docs checks can pass
  local f="$1/AGENTS.md" tmp; tmp="$(mktemp)"
  sed 's/TODO(agent-kit)[^|]*/filled by selftest/' "$f" > "$tmp" && cat "$tmp" > "$f" && rm -f "$tmp"
}

commit_all() { git -C "$1" add -A && git -C "$1" commit -qm "$2"; }

verify_passes() { # verify_passes DIR LABEL
  if (cd "$1" && .agent/bin/verify) > "$WORK/verify.out" 2>&1; then ok "$2: verify passes"
  else bad "$2: verify passes"; sed 's/^/        /' "$WORK/verify.out"; fi
}

scenario_core() {
  echo "core"
  local d; d="$(new_repo core)"
  echo "hello" > "$d/README.md"

  check "dry run succeeds" "$AK" init --dry-run "$d"
  check_not "dry run writes nothing" test -e "$d/AGENTS.md"

  check "init (no languages)" "$AK" init "$d"
  for f in AGENTS.md CLAUDE.md .agent/gates .agent/forbid.rules .agent/mistakes.md .agent/kit.lock \
           .agent/bin/verify .agent/bin/forbid .agent/bin/check-agent-docs .agent/skills/verify/SKILL.md; do
    check "creates $f" test -e "$d/$f"
  done
  check "gitignores evidence" grep -qxF ".agent/evidence/" "$d/.gitignore"
  check "pins LF endings for scripts" grep -qxF ".agent/bin/* text eol=lf" "$d/.gitattributes"
  check "AGENTS.md has done block content" grep -q "Done means evidence" "$d/AGENTS.md"
  check "AGENTS.md under line budget" test "$(wc -l < "$d/AGENTS.md")" -le 150

  commit_all "$d" "adopt agent-kit"
  verify_passes "$d" "stage 0 with TODOs"
  check "TODOs only warn at stage 0" grep -q "WARN" "$d/.agent/evidence/latest/agent-docs.log"
  check "evidence is fresh" sh -c "cd '$d' && .agent/bin/verify --check"
  check "summary.json is valid JSON" python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$d/.agent/evidence/latest/summary.json"

  echo "change" >> "$d/README.md"
  check_not "evidence goes stale after an edit" sh -c "cd '$d' && .agent/bin/verify --check"
  git -C "$d" checkout -q README.md
  (cd "$d" && .agent/bin/verify forbid) >/dev/null 2>&1 || true
  check_not "a partial run is not full evidence" sh -c "cd '$d' && .agent/bin/verify --check"

  printf '<<<<<<< HEAD\nx\n' > "$d/conflict.txt"
  check_not "forbid catches a conflict marker" sh -c "cd '$d' && .agent/bin/verify"
  check "failing gate is reported" grep -q "FORBID \[no-conflict-markers\]" "$d/.agent/evidence/latest/forbid.log"
  check "summary records FAIL" grep -q '"result": "FAIL"' "$d/.agent/evidence/latest/summary.json"
  rm "$d/conflict.txt"

  printf 'forbid: true\n' >> "$d/.agent/gates"
  (cd "$d" && .agent/bin/verify) >/dev/null 2>&1 && code=0 || code=$?
  check "duplicate gate name exits 2" test "$code" -eq 2
  git -C "$d" checkout -q .agent/gates

  printf 'broken line without colon\n' >> "$d/.agent/gates"
  (cd "$d" && .agent/bin/verify) >/dev/null 2>&1 && code=0 || code=$?
  check "malformed gates file exits 2" test "$code" -eq 2
  git -C "$d" checkout -q .agent/gates

  printf 'opt?: definitely-not-a-real-tool --x\n' >> "$d/.agent/gates"
  verify_passes "$d" "optional gate with missing tool"
  check "optional gate shows SKIP" grep -q '"status": "SKIP"' "$d/.agent/evidence/latest/summary.json"
  printf 'req: definitely-not-a-real-tool --x\n' >> "$d/.agent/gates"
  check_not "required gate with missing tool fails" sh -c "cd '$d' && .agent/bin/verify"
  git -C "$d" checkout -q .agent/gates

  # shellcheck disable=SC2016
  echo '- See `docs/missing.md` for details.' >> "$d/AGENTS.md"
  check_not "docs check catches a dead path" sh -c "cd '$d' && .agent/bin/check-agent-docs"
  git -C "$d" checkout -q AGENTS.md

  local out
  out="$("$AK" sync "$d")"
  check "sync of an up-to-date repo changes nothing" grep -q "  0 changes" <<<"$out"
  echo "# local hack" >> "$d/.agent/bin/verify"
  check_not "doctor flags a modified managed file" "$AK" doctor "$d"
  "$AK" sync "$d" >/dev/null
  check "sync restores managed files" cmp -s "$KIT/core/bin/verify" "$d/.agent/bin/verify"
  check "doctor is clean after sync" "$AK" doctor "$d"

  # Managed block refresh must keep project-owned text around it.
  echo "PROJECT NOTE" >> "$d/AGENTS.md"
  awk '/agent-kit:begin core\/done/{print; print "stale text"; skip=1; next} /agent-kit:end core\/done/{skip=0} !skip{print}' \
    "$d/AGENTS.md" > "$WORK/a.md" && cat "$WORK/a.md" > "$d/AGENTS.md"
  "$AK" sync "$d" >/dev/null
  check "sync rewrites a stale managed block" grep -q "Done means evidence" "$d/AGENTS.md"
  check_not "stale block text removed" grep -q "stale text" "$d/AGENTS.md"
  check "project text outside blocks kept" grep -q "PROJECT NOTE" "$d/AGENTS.md"

  # Existing AGENTS.md without markers is kept and gets blocks appended.
  local e; e="$(new_repo existing)"
  printf '# Existing\n\nOur own rules.\n' > "$e/AGENTS.md"
  "$AK" init "$e" >/dev/null
  check "existing AGENTS.md content kept" grep -q "Our own rules." "$e/AGENTS.md"
  check "blocks appended to existing AGENTS.md" grep -q "agent-kit:begin core/done" "$e/AGENTS.md"
  "$AK" init "$e" > "$WORK/init.out"
  check "init twice is idempotent" grep -q "done: 0 changes" "$WORK/init.out"

  "$AK" init --stage 1 "$e" >/dev/null
  check_not "stage cannot go down" "$AK" init --stage 0 "$e"
  check "unknown pack is rejected" sh -c "! '$AK' init --lang cobol '$e' 2>/dev/null"
}

scenario_python() {
  echo "python"
  if ! have ruff || ! have mypy || ! have pytest; then SKIPS+=("python (needs ruff, mypy, pytest)"); echo "  skip"; return; fi
  local d; d="$(new_repo py)"
  mkdir -p "$d/src/demo" "$d/tests"
  cat > "$d/pyproject.toml" <<'EOF'
[project]
name = "demo"
version = "0.1.0"
requires-python = ">=3.12"

[tool.pytest.ini_options]
pythonpath = ["src"]

[tool.mypy]
mypy_path = "src"
EOF
  printf '"""Demo package."""\n' > "$d/src/demo/__init__.py"
  cat > "$d/src/demo/calc.py" <<'EOF'
"""Arithmetic."""


def add(a: int, b: int) -> int:
    """Add two integers."""
    return a + b
EOF
  printf '' > "$d/tests/__init__.py"
  cat > "$d/tests/test_calc.py" <<'EOF'
from demo.calc import add


def test_add() -> None:
    assert add(2, 3) == 5
EOF
  "$AK" init --stage 1 "$d" > "$WORK/init.out" 2>&1 || true
  check "detects python" grep -q "packs: python" "$WORK/init.out"
  check "stage 1 seeds ruff.toml" test -f "$d/ruff.toml"
  check "stage 1 seeds CI workflow" test -f "$d/.github/workflows/verify.yml"
  check "AGENTS.md has python block" grep -q "agent-kit:begin lang/python" "$d/AGENTS.md"
  check_not "stage 1 fails docs with TODOs left" sh -c "cd '$d' && .agent/bin/check-agent-docs"
  fill_agents_md "$d"
  commit_all "$d" "init"
  verify_passes "$d" "python stage 1"
  check "import-linter gate skipped when absent (optional)" grep -q '"name": "imports".*"SKIP"' "$d/.agent/evidence/latest/summary.json"

  printf '\nimport os\n\nHOME = os.environ["HOME"]\n' >> "$d/src/demo/calc.py"
  check_not "python forbid rule catches os.environ in src" sh -c "cd '$d' && .agent/bin/verify forbid"
  git -C "$d" checkout -q src/demo/calc.py

  printf '\n\ndef bad(x):\n    return x\n' >> "$d/src/demo/calc.py"
  check_not "untyped function fails lint/typecheck" sh -c "cd '$d' && .agent/bin/verify lint typecheck"
  git -C "$d" checkout -q src/demo/calc.py
}

scenario_go() {
  echo "go"
  if ! have go; then SKIPS+=("go (needs go)"); echo "  skip"; return; fi
  local d; d="$(new_repo gosvc)"
  mkdir -p "$d/internal/calc" "$d/cmd/app"
  printf 'module example.com/gosvc\n\ngo 1.22\n' > "$d/go.mod"
  cat > "$d/internal/calc/calc.go" <<'EOF'
// Package calc does arithmetic.
package calc

// Add returns a + b.
func Add(a, b int) int { return a + b }
EOF
  cat > "$d/internal/calc/calc_test.go" <<'EOF'
package calc

import "testing"

func TestAdd(t *testing.T) {
	if got := Add(2, 3); got != 5 {
		t.Fatalf("Add(2, 3) = %d, want 5", got)
	}
}
EOF
  cat > "$d/cmd/app/main.go" <<'EOF'
// Command app prints a sum.
package main

import (
	"fmt"

	"example.com/gosvc/internal/calc"
)

func main() { fmt.Println(calc.Add(1, 2)) }
EOF
  "$AK" init --stage 1 "$d" > "$WORK/init.out" 2>&1 || true
  check "detects go" grep -q "packs: go" "$WORK/init.out"
  check "stage 1 seeds .golangci.yml" test -f "$d/.golangci.yml"
  fill_agents_md "$d"
  commit_all "$d" "init"
  verify_passes "$d" "go stage 1"
  if have golangci-lint; then
    check "golangci-lint ran (not skipped)" grep -q '"name": "lint".*"PASS"' "$d/.agent/evidence/latest/summary.json"
    printf '\nfunc Boom() { panic("x") }\n' >> "$d/internal/calc/calc.go"
    check_not "golangci forbidigo bans panic in internal/" sh -c "cd '$d' && .agent/bin/verify lint"
    git -C "$d" checkout -q internal/calc/calc.go
  fi
  printf '\nfunc  Ugly()  {}\n' >> "$d/internal/calc/calc.go"
  check_not "gofmt gate catches unformatted code" sh -c "cd '$d' && .agent/bin/verify format"
  git -C "$d" checkout -q internal/calc/calc.go
}

scenario_rust() {
  echo "rust"
  if ! have cargo || ! cargo clippy --version >/dev/null 2>&1; then SKIPS+=("rust (needs cargo, clippy)"); echo "  skip"; return; fi
  local d; d="$WORK/rs"
  cargo new -q --lib --vcs git "$d"
  git -C "$d" config user.email selftest@example.invalid; git -C "$d" config user.name selftest
  (cd "$d" && cargo generate-lockfile -q --offline)
  cat >> "$d/Cargo.toml" <<'EOF'

[lints.rust]
unsafe_code = "forbid"

[lints.clippy]
all = { level = "deny", priority = -1 }
unwrap_used = "deny"
allow_attributes_without_reason = "deny"
EOF
  "$AK" init --stage 1 "$d" > "$WORK/init.out" 2>&1 || true
  check "detects rust" grep -q "packs: rust" "$WORK/init.out"
  check "stage 1 seeds clippy.toml" test -f "$d/clippy.toml"
  fill_agents_md "$d"
  commit_all "$d" "init"
  verify_passes "$d" "rust stage 1"
  printf '\npub fn first(v: &[u8]) -> u8 { *v.first().unwrap() }\n' >> "$d/src/lib.rs"
  check_not "clippy denies unwrap" sh -c "cd '$d' && .agent/bin/verify lint"
  git -C "$d" checkout -q src/lib.rs
}

scenario_typescript() {
  echo "typescript"
  if ! have npm; then SKIPS+=("typescript (needs npm)"); echo "  skip"; return; fi
  local d; d="$(new_repo tsapp)"
  mkdir -p "$d/src"
  cat > "$d/package.json" <<'EOF'
{ "name": "tsapp", "private": true, "type": "module", "scripts": { "test": "vitest run" } }
EOF
  cat > "$d/tsconfig.json" <<'EOF'
{
  "extends": "./tsconfig.strict.json",
  "compilerOptions": { "target": "es2022", "module": "nodenext", "moduleResolution": "nodenext", "noEmit": true },
  "include": ["src"]
}
EOF
  cat > "$d/src/calc.ts" <<'EOF'
export function add(a: number, b: number): number {
  return a + b;
}
EOF
  cat > "$d/src/calc.test.ts" <<'EOF'
import { expect, test } from "vitest";
import { add } from "./calc.js";

test("add", () => {
  expect(add(2, 3)).toBe(5);
});
EOF
  printf 'node_modules/\n' > "$d/.gitignore"
  printf 'node_modules/\n.agent/evidence/\n' > "$d/.prettierignore"
  if ! (cd "$d" && npm install -s --no-audit --no-fund -D typescript prettier eslint @eslint/js typescript-eslint vitest) > "$WORK/npm.out" 2>&1; then
    SKIPS+=("typescript (npm install failed; offline?)"); echo "  skip (npm install failed)"; tail -5 "$WORK/npm.out"; return
  fi
  "$AK" init --stage 1 "$d" > "$WORK/init.out" 2>&1 || true
  check "detects typescript" grep -q "packs: typescript" "$WORK/init.out"
  check "stage 1 seeds eslint.config.mjs" test -f "$d/eslint.config.mjs"
  fill_agents_md "$d"
  (cd "$d" && node_modules/.bin/prettier --write . >/dev/null)
  commit_all "$d" "init"
  verify_passes "$d" "typescript stage 1"
  check "depcruise gate skipped when absent (optional)" grep -q '"name": "deps".*"SKIP"' "$d/.agent/evidence/latest/summary.json"
  printf 'export function f(x: any): any {\n  return x;\n}\n' > "$d/src/bad.ts"
  check_not "eslint rejects any" sh -c "cd '$d' && .agent/bin/verify lint"
  rm "$d/src/bad.ts"
  printf 'const xs: number[] = [];\nexport const first: number = xs[0];\n' > "$d/src/bad.ts"
  check_not "tsc noUncheckedIndexedAccess catches xs[0]" sh -c "cd '$d' && .agent/bin/verify typecheck"
  rm "$d/src/bad.ts"
}

scenario_multi() {
  echo "multi-pack"
  local d; d="$(new_repo multi)"
  printf 'module example.com/m\n\ngo 1.22\n' > "$d/go.mod"
  "$AK" init "$d" >/dev/null
  "$AK" init --lang python "$d" >/dev/null
  check "lock records both packs" grep -qx "packs=go python" "$d/.agent/kit.lock"
  check "python gates appended" grep -q "(agent-kit pack: python)" "$d/.agent/gates"
  check "python block appended" grep -q "agent-kit:begin lang/python" "$d/AGENTS.md"
  check "go block kept" grep -q "agent-kit:begin lang/go" "$d/AGENTS.md"
  local before; before="$(cat "$d/.agent/gates")"
  "$AK" init --lang python "$d" >/dev/null
  check "colliding gate names get a pack prefix" grep -q "^python-test:" "$d/.agent/gates"
  check "verify accepts the merged gates file" sh -c "cd '$d' && .agent/bin/verify --list"
  check "re-adding a pack does not duplicate gates" test "$before" = "$(cat "$d/.agent/gates")"
}

SCENARIOS=("$@")
[ "${#SCENARIOS[@]}" -gt 0 ] || SCENARIOS=(core multi python go rust typescript)
for s in "${SCENARIOS[@]}"; do "scenario_$s"; done

echo
echo "selftest: $PASSES passed, $FAILS failed${SKIPS[0]+, skipped: ${SKIPS[*]}}"
[ "$FAILS" -eq 0 ]
