# Aaroh

**GSEB Std 12 question-paper generator for teachers** — Android-first Flutter app,
Firebase backend, Gujarati and English from day one.

[![CI](https://github.com/preert/aaroh/actions/workflows/ci.yml/badge.svg)](https://github.com/preert/aaroh/actions/workflows/ci.yml)

Package ID: `in.aartiq.aaroh` · Plan and task list: [`docs/TODO.md`](docs/TODO.md)

> **Status:** Phase 0 (foundations). The Flutter app, Cloud Functions and
> admin panel skeletons exist (tasks 0.6–0.8). Until `packages/` arrives,
> `scripts/bootstrap.sh` reports it as *pending* and still runs every step
> that exists. The full "running against the
> emulators" flow re-verifies at checkpoint 0.CP.

## Repository layout

| Path | What lives there | Created by |
| --- | --- | --- |
| `app/` | Flutter application (Android-first) | task 0.6 |
| `functions/` | Cloud Functions (TypeScript) | task 0.7 |
| `admin/` | Next.js admin panel on Firebase Hosting | task 0.8 |
| `packages/` | Shared Dart packages and test fixtures | tasks 0.10, 5.1 |
| `docs/` | Plan, architecture, ADRs, phase reports | tasks 0.1–0.3 |
| `scripts/` | Bootstrap and test scripts used by CI | tasks 0.1–0.3 |
| `.githooks/` | Local git hooks (commit format, secret scan) | task 0.1 |

## Prerequisites

| Tool | Version | Check |
| --- | --- | --- |
| git | 2.40+ | `git --version` |
| Flutter (stable) | 3.41.4 (pinned — CI pins the same version) | `flutter --version` |
| Dart | bundled with Flutter | `dart --version` |
| Node.js | 26 LTS | `node --version` |
| npm | 11+ | `npm --version` |
| Firebase CLI | 15+ | `firebase --version` |
| JDK | 17+ (Android builds) | `java --version` |
| gitleaks | 8.30+ | `gitleaks version` |
| GitHub CLI (`gh`) | 2.60+ (PR workflow) | `gh --version` |

Install on macOS with Homebrew: `brew install flutter node firebase-cli gitleaks gh`.
JDK 17 comes with Android Studio or `brew install --cask temurin@17`.

## Quick start (clean machine)

```sh
git clone https://github.com/preert/aaroh.git
cd aaroh
./scripts/bootstrap.sh
```

`bootstrap.sh` verifies every prerequisite, activates the git hooks
(`core.hooksPath = .githooks`), runs the hook test suite, and installs each
project's dependencies when the project exists. It exits non-zero if any step
fails — the same script runs in CI, so README and CI cannot drift apart.

## Running the projects

> These commands work once the skeletons exist (tasks 0.6–0.8). The bootstrap
> script prints `pending` for anything not yet created.

```sh
# Flutter app (task 0.6) — dev flavor; use stage/prod to match
cd app && flutter run --flavor dev --dart-define=FLAVOR=dev

# Cloud Functions (task 0.7) — builds, then runs on the local emulators
cd functions && npm run serve

# Admin panel (task 0.8) — emulator mode points the client SDK at the
# local auth/firestore emulators (start those first)
cd admin && NEXT_PUBLIC_USE_EMULATORS=1 npm run dev

# Firebase emulators (firebase.json, task 0.7)
firebase emulators:start
```

Never point any command at a production Firebase project. Local work uses the
emulator suite; shared work uses the **dev** project only.

## Tests

```sh
./scripts/test-commit-msg-hook.sh   # git hook tests (exists today)
./scripts/bootstrap.sh              # full clean-machine setup check
cd app && flutter test               # task 0.6 onwards
cd functions && npm test             # task 0.7 onwards
firebase emulators:exec --project demo-aaroh \
  "npm --prefix functions run test:emulators"   # rules + smoke, task 0.7
cd admin && npm test                 # task 0.8 onwards
firebase emulators:exec --only auth,firestore --project demo-aaroh \
  "npm --prefix admin run test:e2e"  # admin smoke, task 0.8
```

Strategy, coverage floors and fixture rules: [`docs/TESTING.md`](docs/TESTING.md).

## Documentation

| Document | Contents |
| --- | --- |
| [`docs/TODO.md`](docs/TODO.md) | **Source of truth** — plan, rules, decisions, phases |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Context diagram, stack, data flow, environments |
| [`docs/TESTING.md`](docs/TESTING.md) | Test strategy, floors, how to run tests |
| [`docs/GIT_WORKFLOW.md`](docs/GIT_WORKFLOW.md) | Branches, commits, PR loop, releases |
| [`docs/DECISIONS/`](docs/DECISIONS/) | ADR process and index |
| [`SECURITY.md`](SECURITY.md) | Secret handling, reporting, security rules policy |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Definition of done and the task loop |
| [`CHANGELOG.md`](CHANGELOG.md) | Released and unreleased changes |

## Security

Never commit secrets, `.env` files, keystores, service-account files,
`google-services.json` or `GoogleService-Info.plist`. A gitleaks pre-commit hook
and a CI secret scan both enforce this. See [`SECURITY.md`](SECURITY.md) to
report a vulnerability.
