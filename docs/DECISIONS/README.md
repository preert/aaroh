# Architecture decision records

An ADR records one decision that is expensive to reverse: architecture, library,
cost or security. Keep them short, one file each, in this folder.

## How to write one

1. Copy [`TEMPLATE.md`](TEMPLATE.md) to `NNNN-<slug>.md` (four digits).
2. Fill in the sections; *Status* starts as `Proposed`.
3. Link it from the index below and from the task that needs it.
4. When the owner approves it, set *Status* to `Accepted` and add the date.

## Numbering — reserved by `docs/TODO.md`

The plan reserves these numbers; do not reuse or renumber them.

| ADR | Topic | Task | Status |
| --- | --- | --- | --- |
| ADR-0001 | [Stack and defaults](0001-stack-and-defaults.md) (why packs, not live Firestore reads) | 0.4 | **Proposed — awaiting owner approval** |
| ADR-0002 | Name and IDs (Aaroh, `in.aartiq.aaroh`) | 0.5 | not started |
| ADR-0003 | PDF engine | 0.14 | not started |
| ADR-0004 | Content digitization workflow | 0.16 | not started |
| ADR-0005 | Content protection (pack encryption, trace marker) | 0.17 | not started |
| ADR-0006 | Question content schema | 1.2 | not started |
| ADR-0007 | Auth delivery fallbacks | 3.1 | not started |

Next free number for anything else: **ADR-0008**.

## Recorded decisions (owner answers, no ADR number needed)

| Date | Decision | Answer |
| --- | --- | --- |
| 2026-12-17 | Where the code lives | GitHub repository `preert/aaroh`. Created private; the owner then chose to make it **public**, because GitHub gates required status checks (branch protection and rulesets) on paid plans for private repos. No secrets are in the repository (gitleaks enforced locally and in CI) |
| 2026-12-17 | Task 0.2 acceptance timing | Docs and bootstrap CI land in 0.2; the full "app, functions and admin on emulators" proof re-verifies at checkpoint 0.CP |
