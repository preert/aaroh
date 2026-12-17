#!/usr/bin/env bash
# Validates commit messages in a range with .githooks/commit-msg — the same
# validator the local hook uses, so local and CI rules cannot drift.
#
# Usage: check-commits.sh [range]
#   no argument: origin/<base>..HEAD on pull requests (GITHUB_BASE_REF),
#                <before>..HEAD on pushes (GITHUB_EVENT_BEFORE),
#                HEAD^..HEAD otherwise.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
HOOK="$ROOT/.githooks/commit-msg"

range="${1:-}"
if [ -z "$range" ]; then
  if [ -n "${GITHUB_BASE_REF:-}" ]; then
    git fetch --quiet origin "$GITHUB_BASE_REF"
    range="origin/$GITHUB_BASE_REF..HEAD"
  elif [ -n "${GITHUB_EVENT_BEFORE:-}" ] && [ -n "${GITHUB_EVENT_BEFORE%%0*}" ] &&
    git cat-file -e "${GITHUB_EVENT_BEFORE}^{commit}" 2>/dev/null; then
    range="${GITHUB_EVENT_BEFORE}..HEAD"
  elif git rev-parse --verify --quiet "HEAD^" >/dev/null; then
    range="HEAD^..HEAD"
  else
    range="HEAD"
  fi
fi

echo "checking commits in: $range"
commits="$(git rev-list "$range")"
if [ -z "$commits" ]; then
  echo "no commits to check"
  exit 0
fi

fail=0
for sha in $commits; do
  subject="$(git log -1 --format=%s "$sha")"
  tmp="$(mktemp)"
  git log -1 --format=%B "$sha" >"$tmp"
  if out="$("$HOOK" "$tmp" 2>&1)"; then
    printf 'ok   %s %s\n' "${sha:0:8}" "$subject"
  else
    printf 'FAIL %s %s\n' "${sha:0:8}" "$subject"
    printf '%s\n' "$out"
    fail=1
  fi
  rm -f "$tmp"
done

if [ "$fail" -ne 0 ]; then
  echo "commit lint failed — see docs/GIT_WORKFLOW.md for the format"
  exit 1
fi
echo "all commits are conventional"
