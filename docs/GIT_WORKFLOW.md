# Git workflow

Rules come from [`docs/TODO.md`](TODO.md) §2.1–§2.2; this document is the
practical guide.

## Branches

| Branch | Purpose |
| --- | --- |
| `main` | releases only; merges come from `develop` at checkpoints, tagged `v0.N.0` |
| `develop` | integration; every task PR targets this branch |
| `feature/<id>-<slug>` | one task, e.g. `feature/5.7-autofill-engine` |
| `fix/<id>-<slug>` | bug fixes |
| `spike/<name>` | throwaway experiments; only the written ADR is merged |
| `release/*`, `hotfix/*` | release preparation and urgent production fixes |

Never force-push `main` or `develop`; never rewrite pushed history.

## Commits

Conventional Commits, subject ≤ 72 characters:

```
type(scope): imperative summary

Why the change was needed.

Refs: <task id>
```

Types: `feat`, `fix`, `test`, `docs`, `refactor`, `perf`, `build`, `ci`, `chore`.
Breaking changes add `!` after the scope and a `BREAKING CHANGE:` footer.

Enforcement is dual:

- **Locally:** `.githooks/commit-msg` rejects anything else. Hooks are active
  after `./scripts/bootstrap.sh` (`git config core.hooksPath .githooks`).
- **In CI:** the *Commit lint* job runs the same validator over every commit in
  the PR.

Git-generated `Merge …` / `Revert …` messages are exempt.

One logical change per commit; build and tests pass at every commit; tests ship
with the code they cover.

## Secrets

`.githooks/pre-commit` runs `gitleaks git --staged` on every commit; CI runs
gitleaks over the full history. Never commit secrets, `.env`, keystores,
service-account files or `google-services.json` / `GoogleService-Info.plist`.
`.env.example` holds placeholders only. See [`SECURITY.md`](../SECURITY.md).

## The task loop

1. Mark the task `[~]` in `docs/TODO.md`; branch `feature/<id>-<slug>` from `develop`.
2. Restate scope and acceptance criteria in ≤ 5 lines.
3. Write tests first or alongside; implement the minimum that passes.
4. Format, lint and full tests of every touched package — all green.
5. Update the docs named in TODO.md §2.4 and add a line under `[Unreleased]` in
   `CHANGELOG.md`.
6. Commit (small, atomic), open a PR into `develop`, wait for green CI,
   squash-merge, delete the branch.
7. Mark `[x]` and post the task report (commands with result lines, coverage
   change, files touched, open questions).
8. Next task — never batch tasks into one PR.

## Required checks

`develop` and `main` are protected: the **CI Gate** job must pass, and merge
commits are not allowed (squash only). Admins are not exempt, so a red PR cannot
be merged by anyone.

## Releases

At each phase checkpoint: merge `develop` into `main`, tag `v0.<phase>.0`
(annotated, with release notes), move `[Unreleased]` in `CHANGELOG.md` under the
new version. Launch is `v1.0.0`.

## Decisions recorded by the owner (2026-12-17)

| Decision | Answer |
| --- | --- |
| Remote hosting | GitHub repository `preert/aaroh`; required status check **CI Gate** (no admin bypass) and squash merges on `develop`/`main`; force pushes and branch deletion blocked. The owner chose to make the repo **public** on 2026-12-17 — GitHub gates required checks on paid plans for private repos |
| Task 0.2 acceptance timing | Docs + bootstrap CI land now; the "app, functions and admin on emulators" proof re-verifies at checkpoint 0.CP (after tasks 0.6–0.8) |
