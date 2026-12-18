#!/usr/bin/env bash
# Runs every setup step documented in README.md, locally and in CI.
# Fails (exit 1) if any *existing* step fails; steps for projects that do not
# exist yet are reported as "pending" (they activate when tasks 0.6-0.8 land
# and re-verify at checkpoint 0.CP).
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

failures=0
pending=0

ok() { printf 'ok       %s\n' "$*"; }
failed() { printf 'FAILED   %s\n' "$*"; failures=$((failures + 1)); }
skip() { printf 'pending  %s\n' "$*"; pending=$((pending + 1)); }

echo "== Aaroh bootstrap =="

echo "-- prerequisites --"
check_tool() {
  local label="$1" cmd="$2" vercmd="$3" hint="$4" version
  if command -v "$cmd" >/dev/null 2>&1; then
    version="$($vercmd 2>&1 | head -n 1)"
    ok "$label — $version"
  else
    failed "$label missing — $hint"
  fi
}
check_tool git git "git --version" "install git"
check_tool flutter flutter "flutter --version" "install Flutter stable (brew install flutter)"
check_tool dart dart "dart --version" "ships with Flutter"
check_tool node node "node --version" "install Node 26 (brew install node)"
check_tool npm npm "npm --version" "ships with Node"
check_tool firebase firebase "firebase --version" "npm install --global firebase-tools@15"
check_tool java java "java --version" "install JDK 17 (brew install --cask temurin@17)"
check_tool gitleaks gitleaks "gitleaks version" "brew install gitleaks"
check_tool gh gh "gh --version" "brew install gh"

echo "-- git hooks --"
if git config core.hooksPath .githooks >/dev/null 2>&1; then
  ok "core.hooksPath -> $(git config core.hooksPath)"
else
  failed "could not set core.hooksPath"
fi

echo "-- hook tests --"
if ./scripts/test-commit-msg-hook.sh; then
  ok "hook tests passed"
else
  failed "hook tests failed"
fi

echo "-- firebase config placeholders --"
if ./scripts/init-firebase-config.sh; then
  ok "firebase config placeholders ready"
else
  failed "firebase config placeholders"
fi

echo "-- project dependencies --"
if [ -f app/pubspec.yaml ]; then
  if (cd app && flutter pub get); then ok "app: flutter pub get"; else failed "app: flutter pub get"; fi
else
  skip "app: Flutter skeleton not created yet (task 0.6)"
fi
if [ -f functions/package.json ]; then
  if (cd functions && npm ci); then ok "functions: npm ci"; else failed "functions: npm ci"; fi
else
  skip "functions: Cloud Functions project not created yet (task 0.7)"
fi
if [ -f admin/package.json ]; then
  if (cd admin && npm ci); then ok "admin: npm ci"; else failed "admin: npm ci"; fi
else
  skip "admin: Next.js panel not created yet (task 0.8)"
fi

echo "-- emulators --"
if [ -f firebase.json ]; then
  # Proves the suite starts on a clean machine; the real smoke and deny-all
  # rules tests run in the CI Emulators job (`npm run test:emulators`).
  if firebase emulators:exec --only auth,firestore,storage --project demo-aaroh "true"; then
    ok "emulator suite starts (interactive: firebase emulators:start)"
  else
    failed "emulator suite"
  fi
else
  skip "emulator suite not configured yet (task 0.7)"
fi

echo "== result: $failures failed, $pending pending =="
[ "$failures" -eq 0 ]
