# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Repository bootstrap: monorepo layout (`app`, `functions`, `admin`, `packages`,
  `docs`), `main` and `develop` branches, pull request template, CODEOWNERS and a
  Conventional Commits hook with its test suite. (0.1)
- Documentation skeleton: README with clean-machine bootstrap steps,
  ARCHITECTURE with context diagram, TESTING, GIT_WORKFLOW, SECURITY,
  CONTRIBUTING, ADR template and index, plus `scripts/bootstrap.sh` and the CI
  bootstrap job that runs the README steps. (0.2)
- CI v1: commit lint (same validator as the local hook), gitleaks history scan,
  dependency audit (npm audit + osv-scanner), guarded App/Functions/Admin/
  Emulators jobs with caching, and a CI Gate job required on `develop` and
  `main`; proven that a deliberately failing test blocks a merge. (0.3)
- ADR-0001: stack and content-delivery defaults — criteria, rejected
  alternatives per layer, and the argument for signed chapter packs over live
  Firestore reads. (0.4)
- Admin skeleton: Next.js 16 panel with a staff sign-in stub, an
  emulator-aware Firebase client config (unit-tested), a live emulator status
  probe, and a Playwright smoke suite that runs against the local emulator
  suite in CI and `bootstrap.sh`. (0.8)
- Flutter app skeleton: dev/stage/prod flavors with per-flavor Firebase config
  (real values never committed, placeholder examples wired into bootstrap and
  CI), Riverpod + go_router, light/dark themes, en/gu localizations, error
  boundary, logger, strict lints, widget tests and an on-emulator integration
  test for launch and language switch. (0.6)
- Firebase skeleton: three projects (`aaroh0211` dev, `aaroh-stage`,
  `aaroh-prod`) with Firestore in `asia-south1`, `firebase.json` +
  `.firebaserc`, the emulator suite (auth, firestore, storage) locally and in
  CI, deny-all Security Rules with emulator tests (smoke round-trip plus
  unauthenticated read/write/download denied), a TypeScript Cloud Functions
  scaffold with a health endpoint, and the real dev config wired into the
  app's gitignored `firebase_options_dev.dart` with `Firebase.initializeApp`
  at startup. (0.7)

### Changed

- Sign-in decision D6: **Google Sign-In** replaces phone OTP — no SMS, no
  per-message cost, no Blaze dependency for auth (owner, 2026-12-18).
- Blaze plan deferred: all three Firebase projects stay on the free Spark
  plan until the first Cloud Functions deploy (1.7) or Secret Manager use
  (1.14); budget alerts are configured then (owner, 2026-12-18). (0.7)
