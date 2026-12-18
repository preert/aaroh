# Testing strategy

Rules come from [`docs/TODO.md`](TODO.md) §2.3; this document explains how they
are applied and which commands run where.

## Test pyramid

- **Many unit tests** — pure logic: `paper_core`, auto-fill, marks arithmetic,
  entitlements, import validation, rule parsing.
- **Fewer integration and contract tests** — Cloud Functions against the Firebase
  emulator suite, Security Rules tests, repository tests with fake APIs.
- **A few end-to-end tests** of the critical flow: login → browse → compose → PDF.

## Floors (never decrease)

| Area | Floor |
| --- | --- |
| Domain logic (`paper_core`, auto-fill, marks, entitlements) | ≥ 90 % |
| Backend (functions, rules) | ≥ 80 % |
| App overall | ≥ 70 % |

## Hard rules

1. **No tests, no done.** Spikes and docs tasks are the exception: their
   evidence file replaces tests.
2. **Bugs:** a failing test that reproduces the bug comes first; the fix lands in
   the same PR.
3. **Deterministic:** no real network, clock or randomness in unit tests — fakes
   and seeds only. A flaky test is a bug: fix or quarantine it within 48 hours
   with an issue.
4. **Gujarati by default:** every text-heavy test uses Gujarati *and* English
   fixtures, including conjuncts, vowel signs, digits and mixed-script lines.
5. **PDF output:** golden/visual tests with pinned fonts and fixtures. Any
   golden change needs the owner's approval in the PR.
6. **Contracts:** OpenAPI is the source of truth; every endpoint has a contract
   test and an authorization-negative test (from Phase 1).
7. **Never** skip, disable or weaken a test to get to green.

## Running tests

| Package | Command | Available since |
| --- | --- | --- |
| Repo hooks | `./scripts/test-commit-msg-hook.sh` | task 0.1 |
| Commit messages | `./scripts/check-commits.sh [range]` | task 0.3 |
| Dependency audit | `./scripts/dependency-audit.sh` | task 0.3 |
| README bootstrap | `./scripts/bootstrap.sh` | task 0.2 |
| App | `cd app && flutter analyze && flutter test` | task 0.6 |
| App coverage | `cd app && flutter test --coverage` | task 0.6 |
| App on emulator | `cd app && flutter test integration_test --flavor dev --dart-define=FLAVOR=dev -d <device>` | task 0.6 |
| Functions | `cd functions && npm run lint && npm test` | task 0.7 |
| Admin | `cd admin && npm run lint && npm test` | task 0.8 |
| Admin smoke | `firebase emulators:exec --only auth,firestore --project demo-aaroh "npm --prefix admin run test:e2e"` (Playwright vs emulators) | task 0.8 |
| Security Rules | `firebase emulators:exec --project demo-aaroh "npm --prefix functions run test:emulators"` (smoke + deny-all tests) | task 0.7 |
| End-to-end | per package (`flutter drive`, Playwright) | phases 3–6 |

Run **every** test of every touched package before a PR. CI runs the same
commands (`.github/workflows/ci.yml`), so local green and CI green are the same
thing.

## CI mapping

| CI job | What it proves |
| --- | --- |
| Detect projects | reports which of `app`, `functions`, `admin` and `firebase.json` exist; the project jobs gate on it |
| Bootstrap | README steps run on a clean machine |
| Commit lint | every PR commit is a Conventional Commit |
| Secret scan | gitleaks finds no secrets in history or diff |
| Dependency audit | no known-vulnerable dependencies |
| App / Functions / Admin | lint, test and build of each project (skipped until the project exists) |
| Emulators | Security Rules and function integration tests |
| CI Gate | all required jobs above succeeded |

## Coverage reporting

Coverage is captured per package (`flutter test --coverage`,
`lcov`/`npm` equivalents) and must never drop below the floors. When coverage
reporting is wired into CI (app and functions tasks), the PR comment shows the
before → after delta; the task report must quote it.
