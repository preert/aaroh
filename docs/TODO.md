# Aaroh — Master Task List

*Prepared by Claude · 16 December 2026 · v1.0 for your review · download as Markdown and save as `docs/TODO.md`*

## 1. How to use this file

This is the single source of truth for what gets built, in what order, and how each step is proven. Your coding agent reads it at the start of every session, works on exactly one task at a time, and stops at every checkpoint (`N.CP`) until you reply `APPROVED phase N`.

- **Start of every session:** read §2 and the active phase, run `git status` and `git log -5`, and state the active task ID.
- **Scope control:** nothing gets built that is not in this file. New ideas go to the Backlog section at the end.
- **Legend:** `[ ]` todo · `[~]` doing · `[x]` done · `[!]` blocked (add the reason) · `[-]` cancelled (add the reason; never delete a task).
- **Tags:** **\[RISK\]** can change the plan, so its spike runs first. **\[YOU\]** needs a decision, account or signature from you; the agent cannot do it.
- **Task line:** `- [ ] N.M Title — Done when … · Tests … · Needs …`
- **Estimate:** roughly 4–6 months with 2–3 engineers (Firebase removes most backend work and the launch scope is small). Phases 1–2 (backend, admin) and 3–4 (app) can overlap after Phase 0 if you have separate people or agents; each still follows the same rules and gets its own checkpoint.

## 2. Working rules (every task, every phase)

### 2.1 The loop

1. Mark the task `[~]`. Create `feature/<id>-<slug>` from `develop` (example: `feature/5.7-autofill-engine`).
2. Restate scope and acceptance criteria in five lines or fewer.
3. Write tests first or alongside, then implement the minimum that passes.
4. Run format, lint and the full test suite of every touched package. Everything must be green. Never skip or disable a test to get there.
5. Update docs (§2.4).
6. Commit (§2.2), open a PR into `develop`, wait for green CI, squash-merge, delete the branch.
7. Mark `[x]` and post the task report: what changed, the exact commands run with their result lines, coverage change, files touched, open questions.
8. Move to the next task. Never batch several tasks into one PR.

### 2.2 Git rules

- **Branches:** `main` (releases only), `develop` (integration), `feature/*`, `fix/*`, `spike/*` (throwaway; only the written ADR is merged), `release/*`, `hotfix/*`.
- **Commits:** Conventional Commits, `type(scope): imperative summary`, 72 characters max. Types: feat, fix, test, docs, refactor, perf, build, ci, chore. The body says why; the footer says `Refs: 4.3`. Breaking changes use `!` plus a `BREAKING CHANGE:` footer.
- **Atomic:** one logical change per commit; build and tests pass at every commit; tests ship with the code they cover.
- **Never commit** secrets, `.env`, keystores, service-account files or build output. `.env.example` holds placeholders only. gitleaks runs as a pre-commit hook and in CI.
- **History:** no force-push to `main` or `develop`; no rewriting pushed history.
- **Releases:** at each phase end merge `develop` into `main` and tag `v0.<phase>.0` (annotated, with release notes). Launch is `v1.0.0`.

### 2.3 Testing discipline

- **Pyramid:** many unit tests, fewer integration and contract tests, a few end-to-end tests of the critical flow (login → browse → compose → PDF).
- **No tests, no done.** Spike and docs tasks are the exception: their evidence file replaces tests.
- **Bugs:** a failing test that reproduces the bug comes first; the fix lands in the same PR.
- **Coverage floors:** domain logic (`paper_core`, auto-fill, marks, entitlements) ≥ 90%; backend ≥ 80%; app overall ≥ 70%; never decrease.
- **Deterministic:** no real network, clock or randomness in unit tests (use fakes and seeds). A flaky test is a bug: fix or quarantine it within 48 hours with an issue.
- **Contracts:** OpenAPI is the source of truth. Every endpoint has a contract test and an authorization-negative test.
- **Gujarati by default:** every text-heavy test uses Gujarati and English fixtures, including conjuncts, digits and mixed-script lines.
- **PDF output:** golden/visual tests with pinned fonts and fixtures. Any golden change needs your approval in the PR.
- **Security in CI:** secret scan, dependency audit and static analysis on every PR.
- **Evidence:** reports must paste the command and its summary line. A bare “tests pass” means the task is not done.

### 2.4 Documentation rules

Every task adds one line under `[Unreleased]` in `CHANGELOG.md`. On top of that:

| Change | Also update |
| --- | --- |
| API endpoint or field | `docs/api/openapi.yaml` and its contract test |
| Database schema | the migration and the ERD in `docs/ARCHITECTURE.md` |
| Architecture, library or policy decision | a new ADR in `docs/DECISIONS/` |
| New command, env var or setup step | `README.md` |
| New test tool or strategy | `docs/TESTING.md` |
| User-visible behaviour | `docs/user-guide/` (Gujarati and English) |
| Analytics event | `docs/analytics-events.md` |
| Alerts, backups, deploys | `docs/runbooks/` |

### 2.5 Definition of Done (per task)

Acceptance criteria met · tests written and green in CI · lint and format clean · docs updated · PR merged · task report posted · no new TODO or FIXME without an issue number.

### 2.6 Checkpoint protocol (`N.CP`)

At the end of every phase the agent must:

1. Confirm every task is `[x]` and every acceptance criterion has a passing test or a documented manual check.
2. Run the full test suite, lint and build from a clean checkout and paste the results.
3. Evaluate the phase’s exit gate: PASS or FAIL, with evidence.
4. Write `docs/phases/phase-N-report.md` (template in Appendix A).
5. Refresh ARCHITECTURE, OpenAPI and README; move `[Unreleased]` in CHANGELOG under the new version.
6. Merge `develop` into `main` and tag `v0.N.0`.
7. **Stop** and wait for `APPROVED phase N`. If the gate fails, add fix tasks and repeat.

## 3. Decisions needed from you \[YOU\]

| # | Decision | Status | Value, or the default if still open |
| --- | --- | --- | --- |
| D1 | App name and package ID | Locked | Aaroh · `in.aartiq.aaroh` (a package ID can never change after upload; trademark and Play-name check still to do, B1) |
| D2 | Play Console account type | Locked | Personal account: a closed test with at least 12 testers for 14 continuous days is required before production |
| D3 | MVP audience | Locked (default) | Teachers only, 18+; no student accounts until a parental-consent flow exists |
| D4 | Launch scope | Locked | GSEB Std 12 only, 1–2 chapters of one subject first; confirm the board’s syllabus-change calendar before widening |
| D5 | First publishers and the format they will give content in | Open, before Phase 2 | Four candidates in §3.1; Phase 2 runs on sample content you own until one signs |
| D6 | Sign-in method | Locked | Firebase Authentication with **Google Sign-In** (owner, 2026-12-18 — supersedes the earlier phone-OTP default; recorded in `DECISIONS/`. Phase 3 task wordings updated when reached) |
| D7 | Billing path after the free year | Open, before R3 (the schema supports it from 1.12) | Decide with the Play Payments policy open in front of you |
| D8 | Hosting | Locked | Firebase on Google Cloud, Mumbai region; monthly budget cap still to set |
| D9 | Budget for OCR and AI APIs and for Gujarati data entry | Open, before 0.16 | The spike runs on a small capped budget |
| D10 | Target launch date | Open | Plan estimate is 4–6 months |
| D11 | Data store | Locked | Firestore holds questions and app data; signed chapter packs in Cloud Storage are what the app downloads |
| D12 | Which subject, medium and chapters to start with | Open, before Phase 1 | One subject, 1–2 chapters, in the medium your first publisher can actually give you |

### 3.1 Launch scope and publishers

The launch is GSEB Std 12, one subject, 1–2 chapters. Other standards, subjects and boards are later content additions, not code changes: blueprints, packs and the data model are already per standard, subject and syllabus year. A few hundred questions is enough, so digitization (0.16, 2.7) can be a typist workflow with OCR assist, and the mandatory closed test can run on this small build.

| Publisher | What they publish for GSEB Std 12 | Notes |
| --- | --- | --- |
| Navneet Education Ltd (Mumbai) | Gujarati-medium digests, question collections and model papers | Large private publisher; holds the copyright on its question collections |
| Liberty Publication (Ahmedabad) | The To The Point guide series for Science and Commerce | Local, likely the quickest to reach |
| Kumar Prakashan Kendra | Science series such as Physics Darpan in Gujarati | Already listed in the existing store app you analysed |
| Gujarat State Board of School Textbooks | The official Std 12 textbooks | The board, not a private publisher; ask in writing what you may reuse from textbook exercises |

Questions taken from a board textbook belong to the board, and questions in a private guide belong to that publisher. Write to each one and never scrape. Ask every publisher which Std 12 subjects they hold in Gujarati medium, then choose the first chapter by what a publisher will actually give you. Other regional publishers exist: ask five Std 12 teachers which guides they really use and add those names. Contact details are for you to collect.

## 4. Default tech stack (confirmed or changed in ADR-0001)

- **App:** Flutter (stable) with Dart 3, Riverpod, go\_router, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `firebase_crashlytics`, `firebase_app_check`, Drift (SQLite) for downloaded chapter packs, WorkManager for background work, gen\_l10n (English, Gujarati). Android minSdk 26, targetSdk 36, application ID `in.aartiq.aaroh`.
- **Sign-in:** Firebase Authentication with Google Sign-In (owner decision 2026-12-18; the earlier phone-OTP default needed Blaze for SMS and billed per message). Custom claims carry roles (teacher, editor, reviewer, publisherAdmin, admin) and the entitlements version.
- **Data:** Firestore in the Mumbai region is the authoring and metadata database, protected by Security Rules that are tested in the Firebase emulator suite. Cloud Storage holds media and the signed chapter packs. Cloud Functions (TypeScript) handle import, publish and pack building, entitlement checks, duplicate detection and scheduled jobs.
- **Why packs and not live reads:** Firestore bills per document read, so loading thousands of questions per teacher per chapter would cost money and need a network. One signed pack per chapter is a single download, works offline and keeps content protected. Firestore stays the single source of truth for editing.
- **Admin:** Next.js and TypeScript on Firebase Hosting, TipTap editor with KaTeX, staff sign in with Firebase Auth plus MFA, Playwright tests against the emulators.
- **Infrastructure:** one Firebase project each for dev, stage and prod, GitHub Actions, emulator suite in CI, budget alerts on every project.
- **PDF engine:** decided by Spikes A–D. Leading candidate: HTML/CSS templates with KaTeX and Noto Gujarati, rendered through the Android WebView print adapter, with headless Chromium on Cloud Run as the fallback.

## 5. What the research changed

| Finding | Where it landed |
| --- | --- |
| Competing Gujarat apps flag questions already used in earlier papers, let you edit and reuse old papers, add the school’s name and logo, and ship step-by-step solutions | 5.8 repeat guard · 5.13 drafts and history · 3.4 school branding · 6.6 solutions |
| GSEB’s Std 12 pattern reportedly moved from internal options to general options and raised objective weightage; CBSE stays near 50% competency-based (third-party sources, so confirm on the boards’ own documents) | 5.1 and 5.4 support both choice styles · 1.15 blueprints versioned by academic year · 1.4 competency flag and new question types |
| Gujarat textbooks are being revised in stages (Std 9 and 11 from June 2026, per third-party reports) | 1.1 syllabus versions · D4 confirm the 2027–28 calendar · 8.13 content gate |
| Rival generators tag questions by Bloom’s level and NEP competency and build papers from blueprints | 1.4 taxonomy · 5.7 rule-based auto-fill (no AI needed for the MVP) |
| Large papers are split into separate question, solution and answer-sheet files | 6.6 |
| A rival app shuffles questions on every share and can share with or without answers | 6.8 now · R1 sets with shuffle |
| OMR sheet generation is common; OMR scanning is a crowded niche | 6.7 generate now · R6 scanning only if asked |
| Syncfusion’s Flutter PDF library lacks complex-script drawing; a HarfBuzz-based shaper exists for the Dart `pdf` package | Spike A tests it · Spikes B and C are the alternatives |
| Tesseract is weak on Indic scripts; multimodal and Indic-focused document models do better but still need human review | Spike E compares them · 2.7 never auto-publishes |
| DPDP Rules: children’s-data duties start around 13 May 2027 and the school exemption is narrow | D3 teachers-only MVP · 3.5 consent records · 8.3 privacy review |
| Play: new apps and updates must target API 36; 16 KB page-size support is required; new personal accounts need a 12-tester, 14-day closed test | 0.19 CI check · 8.4 · 8.10 · D2 |
| Play Payments policy requires Play Billing for in-app digital content, with an alternative-billing option in India and a consumption-only route | D7 · R3 |
| Paper-leak prevention and role-based access are selling points for school-grade tools | 6.10 trace marker · R7 secure timed release |

## Phase 0 — Foundations and risk spikes

**Goal:** a working repo and pipelines, plus proof that the four riskiest assumptions hold: Gujarati and formula PDFs, live page count, content digitization, content protection. **Estimate:** 2–3 weeks. **Exit gate:** ADR-0003 (PDF engine) accepted with evidence; a Gujarati plus formula sample renders correctly on 3 devices; CI is green on all three skeletons; the 16 KB and API 36 checks pass in CI.

- [x] **0.1** Repo and workflow — monorepo (`/app`, `/functions`, `/admin`, `/packages`, `/docs`), `main` and `develop`, PR template, CODEOWNERS, commit-message hook. *Done when:* a non-conventional commit is rejected locally and in CI. *Tests:* hook script test.
- [x] **0.2** Docs skeleton — README, ARCHITECTURE (with a context diagram), TESTING, GIT\_WORKFLOW, CHANGELOG, SECURITY, CONTRIBUTING, `DECISIONS/` with an ADR template. *Done when:* someone follows the README on a clean machine and gets the app, functions and admin running against the emulators. *Tests:* a CI bootstrap job runs the README steps.
- [x] **0.3** CI v1 — lint, test and build for app, functions and admin; Firebase emulator suite in CI; caching; required checks on `develop` and `main`; gitleaks; dependency audit. *Done when:* a deliberately failing test blocks a throwaway PR.
- [x] **0.4** ADR-0001 stack and defaults (§4) — criteria and rejected alternatives, including why chapter packs and not live Firestore reads. *Done when:* you approve it.
- [!] **0.5** **\[YOU\]** ADR-0002 name and IDs — Aaroh, `in.aartiq.aaroh`; trademark, Play-name, domain and App Store checks recorded. *Done when:* no conflicts are found and the package ID is reserved in a Play Console draft. — **blocked 2026-12-17:** needs the owner's Play Console draft reservation (B2), conflict searches and any rename decision (B1).
- [x] **0.6** Flutter skeleton — dev, stage and prod flavors each with its own Firebase config (never committed), light and dark theme, go\_router, Riverpod, error boundary, logger, English and Gujarati localization, strict lints. *Done when:* the app runs on an emulator in both languages and `flutter analyze` is clean. *Tests:* smoke widget test; integration test for launch and language switch.
- [x] **0.7** Firebase skeleton — three Firebase projects (dev `aaroh0211`, stage `aaroh-stage`, prod `aaroh-prod`) in the Mumbai region, all on the free **Spark** plan (owner decision 2026-12-18: **Blaze deferred** until the first Cloud Functions deploy in 1.7 or Secret Manager use in 1.14, with budget alerts then; the cloud Storage bucket is deferred with it); Firestore, Auth and Functions initialised; emulator suite for local work and CI; deny-all Security Rules baseline. *Done when:* an emulator smoke test passes and a rules test proves an unauthenticated read is denied. *Tests:* Security Rules unit tests in the emulator.
- [ ] **0.8** Admin skeleton — Next.js on Firebase Hosting, staff sign-in stub, Firebase client SDK. *Tests:* Playwright smoke test against the emulators.
- [ ] **0.9** Design system v0 — colour, type and spacing tokens; core components with loading, empty and error states; accessibility baselines (48 dp targets, 4.5:1 contrast, 200% font scale). *Tests:* golden tests per component in light and dark, English and Gujarati.
- [ ] **0.10** Fixtures and device matrix — 40 sample questions (20 Gujarati, 20 English) with fractions, chemical equations, tables, diagrams, either-or and passage-based items, using only content you own or have rights to; device matrix (Android 8 low-RAM, mid-range, tablet, plus emulators). *Done when:* fixtures live in `/packages/fixtures` and the matrix is in TESTING.md.
- [ ] **0.11** **\[RISK\]** Spike A — the Dart `pdf` package with a HarfBuzz-based shaping add-on and Noto Sans Gujarati: conjuncts, vowel signs, digits, bold, mixed Gujarati and English lines. *Done when:* a side-by-side screenshot against a browser reference and a verdict are in `docs/spikes/A.md`.
- [ ] **0.12** **\[RISK\]** Spike B — HTML/CSS with KaTeX and Noto Gujarati rendered to PDF through the Android WebView print adapter (needs a small Kotlin platform channel). *Done when:* render time, peak memory, APK size delta and fidelity are measured on 3 devices in `docs/spikes/B.md`.
- [ ] **0.13** **\[RISK\]** Spike C — the same fixtures rendered server-side by headless Chromium on Cloud Run, as the fallback engine. *Done when:* p95 latency at 50 concurrent requests and cost per 1,000 papers are recorded.
- [ ] **0.14** ADR-0003 PDF engine — decision matrix (fidelity, speed, offline use, size, cost, maintainability) and a fallback plan. *Done when:* you approve it and the golden-test strategy is defined.
- [ ] **0.15** **\[RISK\]** Spike D — live page-count estimation. *Done when:* the predicted page count equals the final PDF’s on at least 95% of 50 fixture papers and updates in under 300 ms at p95.
- [ ] **0.16** **\[RISK\]** Spike E — content digitization on 30 pages you hold rights to, comparing Tesseract (baseline), a cloud OCR service, a multimodal LLM and an Indic-focused document API on text and formula accuracy, cost per page and human-fix minutes per question. *Done when:* ADR-0004 picks a workflow (always with human review; at this volume a typist workflow may win).
- [ ] **0.17** **\[RISK\]** Spike F — content protection: AES-GCM encrypted chapter packs with the key in the Android Keystore, plus a PDF trace marker; the threat model states plainly what is and is not protected. *Done when:* unpacking takes under 1 s per chapter on the mid-range device and ADR-0005 is merged.
- [ ] **0.18** Observability baseline — crash and error reporting wired into the app, functions and admin. *Done when:* a deliberate test crash appears in the dashboards.
- [ ] **0.19** Build compliance in CI — release build targets API 36; native libraries checked for 16 KB alignment (`zipalign -c -P 16 4`). *Done when:* the check runs on the Flutter skeleton’s release build and fails the pipeline if anything is misaligned.
- [ ] **0.20** Firebase guardrails — App Check with Play Integrity enforced in stage and prod, budget alerts per project (Blaze: set up with it, see 0.7). *Done when:* a request without an App Check token is rejected in stage and a test budget threshold fires an alert.
- [ ] **0.CP** Checkpoint (§2.6) against the exit gate above.

## Phase 1 — Firebase backend and content model

**Goal:** content is stored in Firestore, versioned, reviewed, built into signed chapter packs and served, with entitlements ready. **Estimate:** 2–3 weeks.\
**Exit gate:** a seeded 100-question Std 12 chapter in Firestore builds into a pack; the pack downloads from Cloud Storage and passes checksum and signature checks; every Security Rules test passes; a Firestore backup restore drill has succeeded; the cost model is recorded.

- [ ] **1.1** Firestore data model — `boards`, `standards`, `subjects`, `syllabusVersions` (board, standard, subject, academic year, textbook edition), `publishers`, `books`, `chapters`, `topics`, `questions` (with language variants), `blueprints`, `plans`, `entitlements`, `contentVersions`, `auditLogs`, `staff`, `users`. Firestore has no joins or substring search, so the model is designed around the exact queries the app and admin need, with denormalized fields where required and a reviewed `firestore.indexes.json`. *Done when:* the model, query list and index file are reviewed by you. *Tests:* emulator tests run every documented query and fail if one needs a missing index.
- [ ] **1.2** ADR-0006 question content schema — JSON blocks (text, LaTeX math, image, table, list, blank, match-the-following, MCQ options, passage or case with sub-questions) stored in the question document (1 MiB limit; images live in Storage), sanitizer rules, schema versioning. *Tests:* 40+ schema validation cases; XSS sanitizer cases.
- [ ] **1.3** Seeds and data migrations — an idempotent seed script for boards, standards, mediums and subjects (Std 12 first) and a versioned runner for later Firestore data changes. *Tests:* re-running the seed changes nothing; migration dry run reports what it would change.
- [ ] **1.4** Question taxonomy — type (MCQ, fill-in-the-blank, true/false, match, one-word, short, long, numerical, diagram, case-based, source-based, assertion-reason), marks, difficulty, Bloom level, competency-based flag, source (textbook page or exercise, previous-year paper and year), tags. *Tests:* validators reject inconsistent combinations (for example, an MCQ with one option).
- [ ] **1.5** Staff accounts and roles — Firebase Auth staff users with email, password and MFA; custom claims `admin`, `publisherAdmin`, `editor`, `reviewer`, `support` plus a `publisherId` scope. *Tests:* a Security Rules matrix of every role × collection × operation, including cross-publisher access denied.
- [ ] **1.6** Security Rules for app users — deny by default; a teacher reads the catalogue and reads and writes only their own profile and papers; the `questions` collection is not readable by app users at all (content reaches them only through packs). *Tests:* emulator rules tests for guest, teacher without entitlement, teacher with an expired entitlement.
- [ ] **1.7** Content write path — callable Functions for editors with schema validation, optimistic locking through a `version` field, soft delete. *Tests:* function unit tests plus emulator integration tests; stale-version writes are rejected.
- [ ] **1.8** Media service — Cloud Storage uploads with Storage Rules, type, size and dimension validation in a Function, WebP and thumbnails, malware-scan hook. *Tests:* invalid and oversized files rejected; unauthorised uploads denied.
- [ ] **1.9** Review workflow — draft → in review → approved → published → retired, transitions enforced in Functions and rules, audit log on every change, revert to a previous version. *Tests:* a state-machine table test of every legal and illegal transition.
- [ ] **1.10** Bulk import v1 (Excel/CSV template) — upload to Storage triggers a Function; bilingual columns, row-level validation, dry run, downloadable error report, idempotent by `external_id`, batched Firestore writes. *Tests:* 1,000 rows import in under 60 s; re-import creates no duplicates; malformed-file cases.
- [ ] **1.11** Duplicate and quality checks — exact duplicates by normalized-text hash and near-duplicates by a similarity score computed in a Function over the chapter’s questions at import and publish time; warnings for missing answer or solution and marks or type inconsistencies. *Tests:* a labelled set of 50 known duplicate pairs, at least 90% flagged.
- [ ] **1.12** Entitlements and plans — Plan; Entitlement for a user or school over a publisher, book or chapter range with `validFrom`, `validUntil` and a source (promo, purchase, gift); free-tier quotas; a time-boxed free-year promo with expiry and reminder hooks; a Function mirrors the entitlements version into custom claims. *Tests:* boundaries at IST midnight, overlapping entitlements, expiry, quota reset, claims refresh.
- [ ] **1.13** Catalogue read — the app reads the small catalogue collections (standards, subjects, books, chapters) directly from Firestore under rules, with localized names and lock flags derived from claims. *Tests:* rules tests; a read-count check showing a cached catalogue refresh costs a bounded number of reads.
- [ ] **1.14** Chapter-pack builder — on publish a Function builds an immutable, versioned pack per chapter and medium into Cloud Storage with a SHA-256 checksum and an Ed25519-signed manifest (key in Secret Manager); a callable Function checks the entitlement and returns a short-lived signed download URL; a manifest list serves as the delta (`since` version). *Tests:* a tampered pack or manifest is rejected by a reference verifier; rebuild is idempotent; a user without an entitlement gets no URL.
- [ ] **1.15** Blueprint model — per board, standard, subject and academic year: sections, marks, type mix, chapter weightage, difficulty split, competency percentage, and the choice style (internal choice or general option); versioned with `effectiveFrom`. *Done when:* a JSON schema and validator exist and two sample blueprints are seeded, each marked UNVERIFIED until checked against the board’s official document. *Tests:* marks-sum validator; correct version chosen by date.
- [ ] **1.16** Security and abuse baseline — App Check on every callable, per-UID rate limits, Function concurrency caps, bulk-download anomaly alerts, dependency scan. *Tests:* abuse tests: callable without App Check, burst calls, reading another user’s document.
- [ ] **1.17** Backups and environments — daily Firestore export to Cloud Storage plus point-in-time recovery, strict stage and prod separation, secrets only in Secret Manager. *Done when:* a restore drill into a scratch project succeeds and is written up in `docs/runbooks/restore.md`.
- [ ] **1.18** Cost model — count Firestore reads, writes, storage and download egress for a simulated month of 100 active teachers, price them with the current Firebase rates and set budget alerts. *Done when:* the projected monthly bill per 100 teachers is recorded in `docs/cost-model.md`.
- [ ] **1.CP** Checkpoint (§2.6).

## Phase 2 — Admin panel and content pipeline

**Goal:** publisher editors can create, import, review and publish content without developer help. **Estimate:** about 3 weeks. **Exit gate:** a publisher editor (real or sample) imports 100+ questions, a reviewer approves them in the queue, and they appear in the catalogue API; the admin end-to-end suite is green.

- [ ] **2.1** Admin auth and layout — login, 2FA setup, role-based navigation, super-admin publisher switcher. *Tests:* Playwright per role; unauthorized routes redirect.
- [ ] **2.2** Catalogue management — publisher → book → chapter tree with drag-and-drop ordering, covers, status. *Tests:* e2e create, reorder, archive.
- [ ] **2.3** Question editor — block editor with live KaTeX preview, Gujarati and English variants side by side, MCQ options, answer and solution, taxonomy fields, asset upload, preview as it will appear on paper. *Tests:* e2e authoring of an MCQ with a formula and an image; serializer unit tests; Gujarati conjuncts survive save and load.
- [ ] **2.4** Question list and search — filters (chapter, type, difficulty, Bloom, status, tags), Gujarati and English full-text search, bulk actions, keyboard shortcuts. *Tests:* search relevance fixtures; bulk-action permission tests.
- [ ] **2.5** Import UI — template download, upload, error table, dry run, progress, retry. *Tests:* e2e with good and bad files.
- [ ] **2.6** Review queue — reviewer dashboard, side-by-side diff, approve or reject with comments. *Tests:* e2e maker-checker flow; an editor cannot approve their own work.
- [ ] **2.7** Digitization assistant (per ADR-0004) — upload scanned pages, get draft questions from OCR or an LLM, review beside the source image, accept into drafts. Never auto-publish; log the model and confidence. *Done when:* a 20-page sample yields the target share of questions accepted with at most 2 edits (target set from Spike E). *Tests:* pipeline tests on recorded fixtures; cost cap enforced. If ADR-0004 says no-go, build a typist workflow instead: split-screen entry form, spell-check, keyboard-first.
- [ ] **2.8** Quality dashboard — counts by status, missing solutions, duplicates found, per-chapter coverage against target; CSV export.
- [ ] **2.9** **\[YOU\]** Publisher onboarding kit — import template v1, style guide (Gujarati typing, formula entry, image rules), a 10-minute video, tested with a real editor. *Done when:* an editor completes 20 questions unaided and the feedback is logged.
- [ ] **2.10** Versioning and publish — history, compare, rollback; publishing rebuilds chapter packs and shows the download impact. *Tests:* rollback restores exact content; one pack rebuild per publish.
- [ ] **2.11** Takedown and retention — retiring a book or publisher removes it from the catalogue, revokes its packs and puts them on a signed revocation list that apps use to purge local copies (app side lands in 4.8). *Tests:* retired content is unreachable through every API; the revocation list is signed.
- [ ] **2.12** Content QA protocol — sampling checklist (200 questions per release, error rate at most 1%), reviewer guidelines, error taxonomy. *Done when:* the first QA run is recorded in `docs/content-qa/`.
- [ ] **2.CP** Checkpoint (§2.6), including a demo to your first publisher.

## Phase 3 — Auth, profile and consent

**Goal:** teachers can sign up, and the app handles identity, sessions, privacy and deletion correctly. **Estimate:** 2–3 weeks. **Exit gate:** on a real device against staging, fresh install → onboarding → OTP → profile → home passes; token refresh, revoke and delete-account flows are tested; consent records are stored.

- [ ] **3.1** Phone sign-in setup — Firebase Authentication phone provider in dev, stage and prod; SMS region policy India only; Firebase test numbers for development; ADR-0007 records the delivery fallbacks (email link as a second channel, Firebase Phone Number Verification later). *Tests:* emulator auth tests with test numbers; a non-India number is rejected by policy in stage.
- [ ] **3.2** Abuse and cost protection — App Check (Play Integrity) enforced on sign-in and every callable Function, resend cooldown in the app, per-device and per-number limits in a Function, a daily SMS budget alert with a documented kill-switch, the 3,000 SMS per day project cap noted in the runbook. *Tests:* resend-flood and scripted sign-up simulations against the emulator; requests without an App Check token are rejected.
- [ ] **3.3** Sessions and roles — Firebase ID tokens and refresh are handled by the SDK; a Function sets custom claims (role, entitlements version) after profile creation; device registry in Firestore with a per-plan device limit; revoke-all through refresh-token revocation. *Tests:* claims appear after a token refresh; a revoked user is rejected; device limit enforced.
- [ ] **3.4** Profile data — `users/{uid}` holds role (teacher), name, school, optional city or district, standards, mediums and subjects taught, school logo in Storage; data-minimisation review. *Tests:* Security Rules tests (a user reads and writes only their own profile); validation tests.
- [ ] **3.5** Consent and privacy data — consent records (purpose, version, timestamp) written by a Function and immutable from the client, re-consent when the policy changes, 18+ teacher gate at launch, grievance-contact config. *Tests:* consent history cannot be edited from the client; the gate blocks users who declare they are under 18.
- [ ] **3.6** Account deletion and data export — a callable Function deletes the user’s Firestore data, Storage files and Auth account, plus a public web page (Play expects a deletion path in the app and on the web); only legally required invoice data is kept. *Tests:* after deletion no personal data remains in any collection; the export contains everything the user owns.
- [ ] **3.7** App: onboarding and login — language choice, value slides, phone entry (+91), code screen with Firebase auto-retrieval and manual entry, resend timer, error states. *Tests:* widget tests; integration test against the auth emulator.
- [ ] **3.8** App: profile wizard — role → standards, mediums, subjects → school details and logo; resumable and editable. *Tests:* golden and integration tests in English and Gujarati.
- [ ] **3.9** App: session layer — auth-state listener, tokens never logged, logout, forced re-login on revoke, App Check token attached to every call. *Tests:* a revoked session lands on the login screen; tokens never appear in logs (log-scrub test).
- [ ] **3.10** App: guest preview — browse the catalogue and build one sample paper from bundled sample content, watermarked Sample, with a login prompt at export. *Tests:* a guest cannot reach paid content; sample-paper e2e.
- [ ] **3.11** App: consent and legal screens — privacy policy, terms, analytics consent toggle, version-aware re-consent. *Tests:* analytics stays off until consent is given (spy test).
- [ ] **3.12** **\[YOU\]** Reviewer test account for Play — a Firebase test phone number with a fixed code, configured in the console for the Play reviewers and documented in the release checklist. *Tests:* the test number signs in on the prod build and gets a reviewer profile with sample entitlements; removing it blocks access.
- [ ] **3.13** Device e2e — install → onboarding → code → profile → home against stage; token expiry and revoke exercised.
- [ ] **3.CP** Checkpoint (§2.6).

## Phase 4 — Catalogue, library and offline

**Goal:** teachers find and download content once, then work fully offline; entitlements and promo expiry are respected offline. **Estimate:** about 3 weeks.\
**Exit gate:** with airplane mode on, a user opens a downloaded chapter and filters its questions; an interrupted download resumes; tampered packs are rejected; cold start is under 2.5 s on the mid-range test device.

- [ ] **4.1** Local database — Drift schema, migrations, encryption at rest per ADR-0005. *Tests:* a migration test from every earlier schema version.
- [ ] **4.2** Catalogue sync — ETag cache, stale-while-revalidate, pull-to-refresh, offline state. *Tests:* repository tests with a fake API (200, 304, timeout).
- [ ] **4.3** Browse UI — standard chips pre-filled from the profile, medium, publisher and subject filters, book cards with lock badges, empty, error and loading states, tablet grid. *Tests:* widget and golden tests (English and Gujarati, light and dark).
- [ ] **4.4** Search — books and chapters in Gujarati and English, debounce, recents; works offline for downloaded content. *Tests:* ranking fixtures; Gujarati normalization cases (joiners, digits).
- [ ] **4.5** Book detail — chapters with size and question counts, per-chapter or whole-book download, entitlement and promo messaging such as free until a date.
- [ ] **4.6** Download manager — queue with two parallel downloads, pause and resume via Range, retry with back-off, Wi-Fi-only option, free-space check, checksum and signature verification, atomic install, background work that survives process death. *Tests:* kill mid-download, corrupt chunk, tampered manifest, low disk.
- [ ] **4.7** Content ingest — unpack into local tables with a full-text index, encrypted per ADR-0005. *Done when:* 10,000 questions ingest in under 20 s on the mid-range device and filters return in under 100 ms.
- [ ] **4.8** My Library — downloaded items, update badges with what changed, update all, delete, storage usage, auto-update on Wi-Fi, purge of revoked content (from 2.11). *Tests:* update and delta scenarios; storage accounting; a revoked pack is purged on the next sync.
- [ ] **4.9** Offline entitlements — signed entitlement token with an offline grace period (for example 7 days), clock-tamper detection, expiry reminders at 30, 7 and 1 days. *Tests:* fake-clock tests including a backwards clock change and expiry mid-session.
- [ ] **4.10** Analytics v1 — event dictionary, consent-gated, no personal data; events: screen view, search, download started and completed, entitlement blocked. *Tests:* event schema tests; nothing is sent without consent.
- [ ] **4.11** Offline UX — connectivity banner, retry queues. *Tests:* airplane-mode e2e.
- [ ] **4.12** Performance pass — cold start, jank, memory; app-size budget recorded in an ADR and enforced in CI.
- [ ] **4.CP** Checkpoint (§2.6).

## Phase 5 — Paper composer

**Goal:** build a complete paper quickly, by hand or from a blueprint, entirely offline. **Estimate:** 4–5 weeks.\
**Exit gate:** five teachers each build a 50-mark paper in a median under 3 minutes; auto-fill satisfies blueprint constraints on 200 seeded scenarios; a paper survives an app kill and resumes; the live page count matches the final PDF on at least 95% of fixtures.

- [ ] **5.1** `paper_core` package (pure Dart) — Paper, Section, Slot, Choice (internal either-or and general option “attempt any N of M”), QuestionRef, MarksPattern; JSON serialization; invariants. *Tests:* at least 90% coverage; round-trip serialization.
- [ ] **5.2** Marks arithmetic — totals per section and paper including optional questions and sub-question marks, rounding rules. *Tests:* property-based tests: random papers never produce wrong totals.
- [ ] **5.3** Quick pattern input — a compact grammar, for example `1x10 | 2x5 any 3 | 3x4 | 5x2 either-or`, that expands into sections; Gujarati and English error messages; spec in `docs/paper-pattern-grammar.md`. *Tests:* parser fuzzing; 60 valid and invalid examples.
- [ ] **5.4** Visual section builder — add, reorder and remove sections, marks per question, any N of M, instruction text, undo and redo. *Tests:* widget tests; undo and redo property test; screen-reader labels present.
- [ ] **5.5** Blueprint loader — pick board, standard, subject and pattern from server blueprints by academic year; save your own pattern as a template. *Tests:* correct version by date; cached blueprints work offline.
- [ ] **5.6** Question picker — chapter multi-select; filters (type, marks, difficulty, Bloom, competency, previous-year, source); search; formula-rendered preview; add, replace, remove; remaining-marks bar; chapter-coverage chart. *Tests:* filter logic unit tests; widget tests; a 3,000-question list holds 60 fps in a profile run.
- [ ] **5.7** Auto-fill engine v1 (rule-based) — satisfies a blueprint (chapter weightage, type and difficulty mix, competency share), deterministic per seed, honours locked questions, avoids near-duplicates, returns an explanation or the constraints it could not meet. *Tests:* 200 seeded scenarios; under 500 ms on a 5,000-question pool; infeasible blueprints give clear messages.
- [ ] **5.8** Repeat guard — questions used in your last N papers are marked and optionally excluded, synced across devices. *Tests:* marking and exclusion logic; N is configurable; works offline.
- [ ] **5.9** Swap, lock, regenerate — replace with a similar question (same chapter, type, marks), lock a question, regenerate the unlocked ones. *Tests:* similarity constraints; locked items never change.
- [ ] **5.10** Live page count and layout preview (from Spike D) — updates as the paper changes and warns about a nearly empty last page. *Done when:* it matches the final PDF on at least 95% of 50 fixtures.
- [ ] **5.11** Paper details — school (from profile), exam name, class, subject, date, time, duration, total marks, instructions; saved presets.
- [ ] **5.12** Edit in paper — change a question’s text or numbers for this paper only, marked as edited; the shared bank is never altered. *Tests:* overrides persist in drafts and PDFs; the bank stays unchanged.
- [ ] **5.13** Drafts and history — autosave, resume after kill, duplicate or edit an old paper, folders, search. *Tests:* process-death integration test.
- [ ] **5.14** Personal templates — save a paper’s structure and details for reuse.
- [ ] **5.15** **\[YOU\]** Usability test — five teachers, recorded sessions, fix the top five issues. *Done when:* the median time for a 50-mark paper is under 3 minutes and findings are in `docs/research/usability-1.md`.
- [ ] **5.16** Accessibility and layouts — tablet and landscape, TalkBack script, 200% font. *Tests:* layout goldens at three sizes; manual TalkBack checklist.
- [ ] **5.CP** Checkpoint (§2.6).

## Phase 6 — PDF and outputs

**Goal:** print-quality Gujarati and English papers, answer keys and extras, shared in two taps. **Estimate:** 3–4 weeks.\
**Exit gate:** 25 fixture papers × 3 templates pass golden tests; a 10-page paper with 40 images renders on a 3 GB device without crashing; the login-to-saved-PDF e2e passes.

- [ ] **6.1** Paper templates v1 (classic, compact, bilingual) — header and footer, “Page 1 of N”, school logo, widow and orphan control, no question split across pages unless it is long.
- [ ] **6.2** Renderer module per ADR-0003 — a `PdfRenderer` interface with an on-device implementation and a server fallback behind a flag. *Done when:* a 4-page paper renders in under 3 s on the mid-range device and cancel works. *Tests:* renderer contract tests against both implementations.
- [ ] **6.3** Sizes and density — A4, half-page and third-page layouts, margins, font-size presets, a paper-saving compact mode.
- [ ] **6.4** Typography — bundled fonts with license files, Gujarati digits option, numbering styles, mixed-script spacing. *Tests:* golden tests on conjunct-heavy fixtures.
- [ ] **6.5** Maths, chemistry, tables, images — offline KaTeX, image resolution handling, table overflow rules. *Tests:* a fixture and a golden for each.
- [ ] **6.6** Output variants — question paper, answer key, step-wise solutions, marking scheme, blueprint and analysis table (chapters, types, difficulty and marks against the blueprint), and large papers split into separate question, solution and answer-sheet PDFs. *Tests:* the answer key matches fixtures; analysis totals equal paper totals.
- [ ] **6.7** OMR sheet generator — printable 25, 50 and 100-question sheets with a roll-number grid and alignment markers. *Tests:* layout dimensions within ±0.5 mm of the spec.
- [ ] **6.8** Save, share, print — MediaStore saving, share sheet with a with-answers or without-answers choice, print, open in a viewer, readable file names. *Tests:* instrumented tests on API 26, 30, 34 and 36 emulators.
- [ ] **6.9** PDF history — list, re-share, delete, regenerate from the saved paper. *Tests:* the same input gives the same page count and text.
- [ ] **6.10** Leak tracing and branding — per-user trace marker in PDF metadata and a micro-footer, branded footer on the free tier, a threat-model note that makes no DRM claims. *Tests:* the marker is present and survives re-saving.
- [ ] **6.11** Visual regression suite — 25 fixtures × 3 templates, pixel-diff threshold, CI job plus a nightly emulator run; any diff needs your approval.
- [ ] **6.12** Performance and memory — stress test with 10 pages and 40 images on a 3 GB device; progress UI.
- [ ] **6.13** Failure handling — missing font or image, low storage, render timeout, friendly messages, render-failure telemetry. *Tests:* fault-injection tests for each.
- [ ] **6.14** Critical-path e2e — login (fake) → pick a book → auto-fill → edit → generate PDF → the file exists, the page count is right and the extracted text contains an expected Gujarati string.
- [ ] **6.CP** Checkpoint (§2.6).

## Phase 7 — Notifications, support and settings

**Goal:** stay in touch with teachers and let them help themselves, safely. **Estimate:** about 2 weeks.\
**Exit gate:** a push opened from killed, background and foreground states lands on the right screen; no push payload can change app configuration; the publisher dashboard shows real usage.

- [ ] **7.1** Push setup — token registration, opt-in topics by standard, medium and subject, Android 13+ permission primer, channels (updates, offers, downloads).
- [ ] **7.2** Deep links — typed payload schema, a handler for all three app states, unknown payloads ignored safely. *Tests:* an explicit test that no push field can change the API base URL or any config.
- [ ] **7.3** Notification inbox and admin sender — persisted inbox with read state, expiry and rich cards; an admin screen to compose, target, schedule, preview and test-send. *Tests:* targeting and scheduling tests; inbox pagination.
- [ ] **7.4** Settings — language, theme, notification categories, Wi-Fi-only downloads, default paper settings, storage and cache management.
- [ ] **7.5** Help centre — offline FAQ in Gujarati and English, how-to videos, search, and Report a problem with consented diagnostics.
- [ ] **7.6** Support channels — WhatsApp, call and email with a support-hours banner; tickets stored in the backend.
- [ ] **7.7** Support console in admin — look up a teacher by phone, view devices and entitlements, revoke a device, extend or grant an entitlement with a reason; every action audited. *Tests:* Support role only; audit entries written.
- [ ] **7.8** Updates and remote config — Play In-App Updates; signed remote config for minimum supported version, feature flags and a maintenance banner (replaces any hard-coded expiry). *Tests:* a tampered config is rejected; flags default to safe values.
- [ ] **7.9** Rate and share — in-app review prompt after the third successful PDF (with cooldown); share link with a referral code.
- [ ] **7.10** Legal and compliance screens — privacy, terms, grievance officer contact, deletion link, open-source licenses.
- [ ] **7.11** Publisher dashboard v1 — per book and chapter: downloads, papers generated, questions used; aggregated with a minimum cohort of 5; CSV export. *Tests:* small cohorts suppressed; numbers reconcile with raw events.
- [ ] **7.12** Event pipeline — events to daily rollups, retention windows, data dictionary.
- [ ] **7.CP** Checkpoint (§2.6).

## Phase 8 — Hardening, beta and launch

**Goal:** ship v1.0 safely. **Estimate:** 4–5 weeks (plus the closed test if your Play account is personal).\
**Exit gate:** security, privacy, accessibility and performance checklists passed; beta targets met; content readiness gate passed; the staged rollout reaches 100% with no P0 issue for 7 days.

- [ ] **8.1** Security review — OWASP MASVS checklist (baseline profile) for the app, API Top-10 for the backend, secrets scan, dependency audit, TLS-pinning decision (ADR), code obfuscation with symbol upload.
- [ ] **8.2** Light penetration test — automated scan plus manual review of auth, OTP, downloads and entitlements on staging; triage and fix.
- [ ] **8.3** **\[YOU\]** Privacy review — data inventory and flow diagram, retention schedule, DPDP notice and consent checked (children’s-data duties start around 13 May 2027), 72-hour breach runbook, Play Data safety form drafted, counsel sign-off.
- [ ] **8.4** Performance and compliance budgets — cold start, crash and ANR targets, app size, a low-end pass (2 GB RAM, Android 8); the 16 KB page-size and API 36 checks pass on the release build.
- [ ] **8.5** Accessibility audit — TalkBack, 200% font, contrast, touch targets; fix findings.
- [ ] **8.6** **\[YOU\]** Localization QA — a native Gujarati editor reviews every string; pseudo-locale tests for truncation.
- [ ] **8.7** Device compatibility run — Android 8 to 16 on six devices, including aggressive battery managers, for downloads and push; document quirks.
- [ ] **8.8** Backend resilience — load test at 10× expected daily users, index review, alerts (uptime, errors, latency, queue depth), on-call rota, RPO and RTO document, a second restore drill.
- [ ] **8.9** Release engineering — Play App Signing, AAB build in CI, versioning, symbol upload, staged-rollout config, rollback plan, `docs/release-checklist.md`.
- [ ] **8.10** **\[YOU\]** Play Console — listing in Gujarati and English, screenshots, content rating, target audience (teachers, adults), Data safety, reviewer-account instructions, ads declaration (none), payments declaration. If the account is personal and was created after 13 Nov 2023, run the closed test with at least 12 real opted-in testers for 14 continuous days; start it as soon as Phase 6 passes and use it as your first beta.
- [ ] **8.11** Closed beta — 20–50 teachers, onboarding script, WhatsApp group, feedback form, weekly triage. *Proposed targets (tune with you):* crash-free sessions ≥ 99.5%; new users reach their first paper in under 5 minutes; at least 60% of testers generate 3+ papers in week 2.
- [ ] **8.12** Beta fix sprint — every fixed bug gets a regression test.
- [ ] **8.13** **\[YOU\]** Content readiness gate — launch books reach the agreed question coverage per chapter, the QA sample error rate is at most 1%, the syllabus matches the board’s current calendar, and each publisher signs off in writing.
- [ ] **8.14** Final documentation — user guide (Gujarati and English), publisher guide, admin manual, API docs, runbooks, ADR index review, architecture refresh.
- [ ] **8.15** Staged rollout — 5% → 20% → 50% → 100% with go/no-go criteria at each step, a hypercare week, and a post-launch review.
- [ ] **8.CP** Final checkpoint — tag `v1.0.0`.

## After launch — releases R1–R9

Each release is its own mini-phase: same loop, same checkpoint, its own tag. Priorities come from beta feedback and the research above; reorder with data.

- **R1 (v1.1) Sets and worksheets:** sets A/B/C/D with question and option shuffle (answer keys remapped and tested), a worksheet builder with lines-per-mark rules, fit-to-page.
- **R2 (v1.2) My questions:** teachers add and edit private questions, camera → crop → OCR draft, personal tags; school sharing later.
- **R3 (v1.3) Payments and plans:** choose the billing path in an ADR after re-reading the Play Payments policy (Play Billing, India’s alternative billing alongside it, or consumption-only plus school invoices); GST invoices, coupons, refunds, school licences, a publisher revenue-share ledger with monthly statements, and the free-year expiry flow with reminders.
- **R4 (v1.4) AI assist, human in the loop only:** draft questions from chapter text, solution drafts, Gujarati↔English translation drafts, Bloom and difficulty auto-tagging, a similar-question finder. Guardrails: written publisher consent for any use of their content, a review queue, cost caps, an evaluation set.
- **R5 (v1.5) Video lesson recorder (Android):** screen recording with face-cam overlay, pen and highlighter, trim, share.
- **R6 (v1.6) OMR scanning and item analysis:** only if teachers ask; dedicated scanner apps already exist, so differentiate by tying results to your papers and answer keys.
- **R7 (v2.0) Schools:** organization accounts, shared banks, HOD approval, school branding, secure timed release of papers, audit trail.
- **R8 Web teacher portal, iOS, tablet polish.**
- **R9 Student practice and online tests:** only after a DPDP-compliant parental-consent flow exists.

## Track B — business and compliance (non-code) \[YOU\]

These run in parallel with the build. Several have long lead times, so start them early.

| # | Task | Start | Finish before |
| --- | --- | --- | --- |
| B1 | Trademark and Play-name check for Aaroh, domains, App Store name | Phase 0 | 0.5 |
| B2 | Personal Play account: create it now and complete identity verification; the closed test (12 testers, 14 days) is mandatory | Phase 0 | End of Phase 6 |
| B3 | Legal entity or proprietorship details, PAN, GST, bank account | Phase 0 | R3 |
| B4 | Firebase and Google Cloud billing: link a billing account (Blaze), set budget alerts and the India-only SMS region policy. Firebase sends the SMS itself, so you do not register DLT templates (confirm in the Firebase docs); test delivery on Jio, Airtel and Vi during beta | Phase 0 | 0.7 |
| B5 | Publisher agreements: start with Navneet, Liberty Publication, Kumar Prakashan Kendra and the Gujarat State Board of School Textbooks (§3.1); letter of intent, then a licence covering content scope, term, revenue share after year one, takedown rights, ownership of generated papers, usage-data sharing | Now | 2.5 (first real import) |
| B6 | Privacy policy, terms and DPDP notice and consent text in Gujarati and English; grievance officer | Phase 1 | 3.5 |
| B7 | Content team for the first chapters: one or two typists and a reviewer, style guide | Phase 1 | Phase 2 exit |
| B8 | Pricing and revenue-share model; publisher statement format | Phase 4 | End of the free year, and R3 |
| B9 | Recruit 30–50 beta teachers, at least 12 real people for the mandatory closed test; never buy testers | Phase 5 | 8.10 |
| B10 | Support setup: WhatsApp Business number, FAQ, hours | Phase 6 | 7.6 |
| B11 | Payment-gateway merchant onboarding, if used | R3 start | R3 |

## Backlog (ideas, not committed)

- QR code on papers and answer keys linking to teacher-controlled solution videos
- Dyslexia-friendly and large-print paper option
- Quick unit-test generator (a 15-minute test from one chapter)
- Teacher analytics: chapter coverage, difficulty trend, repeated-question report
- Previous-year board papers and model papers section (licensed content only)
- Gujarati voice typing in the editor
- Official board layout templates with the board’s standard instructions
- Cloud sync of drafts across devices
- Result sheets shared on WhatsApp (with OMR)
- More mediums and boards (Hindi medium, CBSE, other state boards)

* Evaluate Firebase Phone Number Verification (SIM-based, no SMS code; announced May 2026 per a third-party blog) to cut OTP cost
* Evaluate upgrading to Identity Platform for blocking functions and higher SMS limits if abuse or volume demands it

## Appendix A — Phase report template

Save as `docs/phases/phase-N-report.md`.

- **Phase, dates, tag:**
- **Scope delivered (task IDs):**
- **Exit gate:** PASS or FAIL, with the commands run and their summary lines
- **Test results and coverage:** before → after
- **Demo steps:** so you can verify it yourself
- **Known issues and tech debt:** with issue links
- **Decisions made:** ADR links
- **Risks for the next phase:**
- **Cost and infrastructure notes:**

## Appendix B — Sources used for the research

- **Competitor features:** QB365 on Capterra (capterra.co.uk/software/1095066/QB365) · Extramarks guide to AI question papers (extramarks.com/blogs/teachers/how-ai-transforms-question-paper-creation/) · Eklavvya (eklavvya.com/blog/automatic-question-paper-generation/) · Exxam On on Google Play (play.google.com/store/apps/details?id=com.examon.qpg) · Paper Generation by StudentBro (apps.apple.com/us/app/id6449958551) · Question Maker AI (apps.apple.com/app/id6450134991) · EvalBee (apps.apple.com/in/app/evalbee/id1537594035)
- **Exam patterns and syllabus (third-party, confirm with the boards):** Careers360 GSEB HSC pattern (school.careers360.com/boards/gseb/gseb-hsc-exam-pattern) · Collegedunia GSEB pattern (collegedunia.com/exams/gseb/exam-pattern) · CBSE 2026-27 pattern summary (blog.matrixhighschool.org/cbse-board-new-exam-pattern/) · GCERT syllabus changes 2026-27 (edum2p.com/gcert-new-syllabus-2026-27-changed-textbooks-list-pdf/) · Gujarat textbook board (gsstb.gujarat.gov.in)
- **Privacy:** DPDP Rules explainers (juriseagle.com/insights/dpdp-children-data-educational-institutions · proems.in/guides/dpdp-act-schools/)
- **Play and Android:** app testing requirements (support.google.com/googleplay/android-developer/answer/14151465) · target API requirements (support.google.com/googleplay/android-developer/answer/11926878) · 16 KB page sizes (developer.android.com/guide/practices/page-sizes) · Payments policy (support.google.com/googleplay/android-developer/answer/10281818)
- **Technical:** Syncfusion forum on complex scripts in Flutter PDF (syncfusion.com/forums/196794/telugu-fonts-are-not-rendering-properly-in-pdf) · hindi\_pdf\_fixer on pub.dev · OCR comparison paper (easychair.org/publications/paper/rwmr/open) · India DLT overview (kb.smsalert.co.in/?p=4447)

* **Publishers and Firebase:** Navneet listing on Bookshare (bookshare.org/browse/book/5126205) · Liberty Publication product listing (eluckybookstore.com/p/std-12-liberty-to-the-point-series-mathematics-part-1-and-2-2026-edition-including-2-special-booklets-english) · Kumar Prakashan Physics Darpan listing (eluckybookstore.com/p/std-12-physics-darpan-part-2-gujarati-2025-edition-kumar-prakashan) · Firebase Authentication pricing explainers (blog.logto.io/firebase-authentication-pricing · supertokens.com/blog/firebase-pricing) · Identity Platform pricing (cloud.google.com/identity-platform/pricing)
