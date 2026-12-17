# Contributing

Thanks for contributing to Aaroh. The plan lives in [`docs/TODO.md`](docs/TODO.md)
— nothing gets built that is not in it; new ideas go to its **Backlog** section.

## Setup

```sh
./scripts/bootstrap.sh
```

That verifies prerequisites, activates the git hooks and runs the hook tests.
Details: [`README.md`](README.md).

## The loop (every task)

1. Take the next unchecked task in `docs/TODO.md`; mark it `[~]`.
2. Branch `feature/<id>-<slug>` from `develop`; restate scope and acceptance
   criteria in ≤ 5 lines.
3. Write tests first or alongside; implement the minimum that passes.
4. Run format, lint and the full tests of every touched package. Everything must
   be green — never skip, disable or weaken a test.
5. Update the docs named in `docs/TODO.md` §2.4 and add a line under
   `[Unreleased]` in `CHANGELOG.md`.
6. Commit with Conventional Commits (≤ 72 chars, `Refs: <task id>` footer),
   open a PR into `develop`, wait for green CI, squash-merge, delete the branch.
7. Mark `[x]` and post the task report: what changed, exact commands with their
   result lines, coverage change, files touched, open questions.
8. Next task. Never batch tasks into one PR.

Checkpoints (`N.CP`) stop the line: after a phase report is written and merged,
wait for `APPROVED phase N` before starting the next phase.

## Definition of done

Acceptance criteria met · tests written and green in CI · lint and format clean ·
docs updated · PR merged · task report posted · no new TODO or FIXME without an
issue number.

## Commits

See [`docs/GIT_WORKFLOW.md`](docs/GIT_WORKFLOW.md). The short version:

```
type(scope): imperative summary   # feat fix test docs refactor perf build ci chore
```

The `commit-msg` hook rejects anything else, and CI re-checks every PR commit.

## Pull requests

Use the PR template. It requires the task id, pasted command output (a bare
"tests pass" does not count) and the checklist. One task per PR.

## Tests

Strategy, floors and fixture rules: [`docs/TESTING.md`](docs/TESTING.md).
Gujarati and English fixtures are mandatory in every text-heavy test.

## Architecture decisions

Anything that changes architecture, cost or security gets an ADR first — use
[`docs/DECISIONS/TEMPLATE.md`](docs/DECISIONS/TEMPLATE.md) and ask the owner
when in doubt.
