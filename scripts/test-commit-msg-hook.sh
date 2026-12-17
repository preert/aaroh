#!/usr/bin/env bash
# Tests for the .githooks commit hooks (Conventional Commits + gitleaks).
# Run: scripts/test-commit-msg-hook.sh   (also run by CI, task 0.3)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOOK="$ROOT/.githooks/commit-msg"
pass=0
fail=0

run_case() {
  local name="$1" expected="$2" message="$3"
  local file actual=0
  file="$(mktemp)"
  printf '%s\n' "$message" >"$file"
  "$HOOK" "$file" >/dev/null 2>&1 || actual=$?
  rm -f "$file"
  if [ "$actual" -eq "$expected" ]; then
    printf 'ok   - %s\n' "$name"
    pass=$((pass + 1))
  else
    printf 'FAIL - %s (exit %d, want %d)\n' "$name" "$actual" "$expected"
    fail=$((fail + 1))
  fi
}

subject72="feat: $(printf 'x%.0s' {1..66})"   # 6 + 66 = 72 chars
subject73="feat: $(printf 'x%.0s' {1..67})"   # 73 chars

echo "# unit: .githooks/commit-msg"
run_case "accepts feat without scope"            0 "feat: add login screen"
run_case "accepts fix with scope"                0 "fix(app): repair OTP resend timer"
run_case "accepts breaking change bang"          0 "feat(api)!: drop legacy pack format"
run_case "accepts scope with dots and dashes"    0 "test(hooks): cover commit-msg validation"
run_case "accepts subject of exactly 72 chars"   0 "$subject72"
run_case "accepts merge message"                 0 "Merge branch 'develop' into feature/0.1"
run_case "accepts subject with body"             0 "chore(repo): initialize repository

Existing workspace files imported as the first commit."
run_case "rejects missing type"                  1 "add login screen"
run_case "rejects unknown type"                  1 "wip: work in progress"
run_case "rejects wrong case type"               1 "Feat: wrong case"
run_case "rejects missing space after colon"     1 "feat:no space after colon"
run_case "rejects subject over 72 chars"         1 "$subject73"
run_case "rejects empty message"                 1 ""

echo "# integration: a real non-conventional commit is rejected by git"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git -C "$tmp" init -q -b main
git -C "$tmp" config user.email "hook-test@example.com"
git -C "$tmp" config user.name "Hook Test"
git -C "$tmp" config core.hooksPath "$ROOT/.githooks"
echo "x" >"$tmp/file.txt"
git -C "$tmp" add file.txt

if git -C "$tmp" commit -q -m "this is not conventional" 2>/dev/null; then
  echo "FAIL - integration: non-conventional commit was accepted"
  fail=$((fail + 1))
else
  echo "ok   - integration: non-conventional commit rejected"
  pass=$((pass + 1))
fi

if git -C "$tmp" rev-parse HEAD >/dev/null 2>&1; then
  echo "FAIL - integration: a commit was created despite the rejection"
  fail=$((fail + 1))
else
  echo "ok   - integration: no commit was created"
  pass=$((pass + 1))
fi

if git -C "$tmp" commit -q -m "feat(test): valid conventional message" 2>/dev/null; then
  echo "ok   - integration: conventional commit accepted"
  pass=$((pass + 1))
else
  echo "FAIL - integration: conventional commit was rejected"
  fail=$((fail + 1))
fi

echo "# integration: gitleaks pre-commit blocks a staged secret"
printf 'aws_key = "AKIA%s"\n' "ABCDEFGHIJ123456" >"$tmp/leak.txt"
git -C "$tmp" add leak.txt
if git -C "$tmp" commit -q -m "feat(test): contains a staged secret" 2>/dev/null; then
  echo "FAIL - integration: commit with a staged secret was accepted"
  fail=$((fail + 1))
else
  echo "ok   - integration: commit with a staged secret rejected"
  pass=$((pass + 1))
fi

echo "# result: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
