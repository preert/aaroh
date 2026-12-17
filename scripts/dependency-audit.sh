#!/usr/bin/env bash
# Audits every dependency lockfile in the repository:
#   - package-lock.json -> npm audit --audit-level=high
#   - pubspec.lock      -> osv-scanner scan source -L <lock>
# Exits 0 with a note while no lockfile exists yet (projects arrive in tasks
# 0.6-0.8); fails when a lockfile exists and its audit finds high-severity
# vulnerabilities.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

audited=0
failed=0

while IFS= read -r lock; do
  dir="$(dirname "$lock")"
  echo "== npm audit: $dir =="
  if (cd "$dir" && npm audit --audit-level=high); then
    audited=$((audited + 1))
  else
    failed=$((failed + 1))
  fi
done < <(find . -name package-lock.json -not -path "*/node_modules/*" -not -path "./.git/*" | sort)

while IFS= read -r lock; do
  echo "== osv-scanner: $lock =="
  if ! command -v osv-scanner >/dev/null 2>&1; then
    echo "osv-scanner missing — install: brew install osv-scanner" >&2
    failed=$((failed + 1))
    continue
  fi
  if osv-scanner scan source -L "$lock"; then
    audited=$((audited + 1))
  else
    failed=$((failed + 1))
  fi
done < <(find . -name pubspec.lock -not -path "*/node_modules/*" -not -path "./.git/*" | sort)

if [ "$failed" -gt 0 ]; then
  echo "== dependency audit: $audited passed, $failed FAILED =="
  exit 1
fi
if [ "$audited" -eq 0 ]; then
  echo "== dependency audit: no lockfiles yet (projects arrive in tasks 0.6-0.8) =="
else
  echo "== dependency audit: $audited lockfile(s) clean =="
fi
