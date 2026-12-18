# ADR-0001: Application stack and content-delivery defaults

- **Status:** Accepted — 2026-12-17 (owner approval, task 0.4)
- **Date:** 2026-12-17
- **Task:** 0.4

## Context

Aaroh must ship in 4–6 months with 2–3 engineers: an Android-first,
offline-capable question-paper generator for GSEB Std 12 teachers, backend on
Firebase only (locked, [`TODO.md`](../TODO.md) §4), Google Sign-In (D6,
changed 2026-12-18),
Gujarati and English from day one, publisher-licensed content that must not be
scrapeable, and costs that stay predictable for a small business. Target
devices run Android 8 (API 26) to 16, with Play's API-36 and 16 KB page-size
requirements. The PDF engine is deliberately *not* decided here — Spikes A–D
lead to ADR-0003 (task 0.14).

## Criteria used for the choices

| # | Criterion | Why it matters |
| --- | --- | --- |
| C1 | Offline capability | Teachers compose papers at school with flaky or no connectivity; the Phase 4 exit gate is airplane-mode operation |
| C2 | Content protection | Publishers licence questions under takedown and ownership terms; bulk scraping must be hard (Spikes F, ADR-0005) |
| C3 | Predictable cost | Cost must scale with *publishing*, not with daily teacher usage; budget alerts on every project |
| C4 | Delivery speed | Small team, fixed 4–6 month window; managed services over custom infrastructure |
| C5 | Testability | Emulator-suite tests in CI for rules, functions and flows; deterministic tests everywhere |
| C6 | Maintainability | Few moving parts, typed code, documented migration paths |
| C7 | Play compliance | targetSdk 36, 16 KB alignment (0.19), personal closed-test account (D2) |

## Decision

The stack of [`TODO.md`](../TODO.md) §4, layer by layer. Rejected alternatives
are recorded with the reason they lost against the criteria above.

| Layer | Choice | Rejected alternatives and why |
| --- | --- | --- |
| App framework | **Flutter** (stable) + Dart 3, minSdk 26 / targetSdk 36, app id `in.aartiq.aaroh` | *Native Kotlin:* two codebases the day the web portal (R8) or iOS lands, slower for one team (C4). *React Native:* weaker typed offline-storage story, more native glue for print/WebView (C1, C4). *Kotlin Multiplatform:* UI layer still young, higher hiring cost (C4, C6). |
| App architecture | **Riverpod** (state/DI), **go_router** (navigation), gen_l10n (en + gu) | *Provider:* legacy, less testable (C5). *Bloc:* more boilerplate for the same result (C4). *Manual DI:* untestable at 90 % coverage floor (C5). |
| Local storage | **Drift (SQLite)** for downloaded packs, drafts and full-text search | *sqflite:* raw SQL, no type safety, painful migrations (C6). *Hive/Isar:* no relational joins or solid FTS for question filters (C1, Phase 4 exit gate). *Room:* Kotlin-only, not usable from Dart. |
| Background work | **WorkManager** | *Plain services:* die with the process; downloads must survive process death (task 4.6). |
| Sign-in | **Firebase Authentication, Google Sign-In** (D6, changed by owner 2026-12-18; supersedes the phone provider below) | *Phone OTP as primary:* needs Blaze for SMS and bills per message — dropped with the auth part of the billing deferral. *Email/password as primary:* more support load for teacher accounts. *Identity Platform:* only if abuse or volume demands it (Backlog evaluation). |
| Authoring database | **Firestore**, Mumbai region (locked D11) | *Postgres/MySQL on Cloud Run:* leaves Firebase-only scope, loses emulator rules testing and managed backups (C4, C5). *Realtime Database:* no useful queries, weaker security model. |
| Content delivery to the app | **Signed, versioned chapter packs in Cloud Storage** — see next section | Live Firestore reads, custom API, static CDN JSON: all rejected below. |
| Compute | **Cloud Functions (TypeScript)** for import, publish, pack build, entitlement checks, duplicate detection, scheduled jobs | *Cloud Run services:* more ops (scaling, rollouts) for no gain at this scale (C4); can take over hot paths later if a Function proves too slow. *Cloud Scheduler + scripts only:* no event triggers for publish. |
| Media | **Cloud Storage** + Storage Rules, validation Function, WebP and thumbnails | Local filesystem: not shareable between admin and app. |
| Admin panel | **Next.js + TypeScript on Firebase Hosting**, TipTap + KaTeX, staff sign-in with MFA | *Separate hosting (Vercel etc.):* second bill, second identity story, outside Firebase-only scope. *Server-rendered custom app:* more ops (C4). |
| Environments | **dev / stage / prod** Firebase projects, emulator suite locally and in CI, budget alerts per project | Single project: untestable rule changes against real data (C5, security rules). |
| CI | **GitHub Actions** (delivered in task 0.3) | Other CI vendors: no material gain, more secrets to manage. |
| PDF engine | **Deferred to ADR-0003** after Spikes A–D (tasks 0.11–0.14) | Deciding now would guess at fidelity, speed and cost evidence that the spikes exist to produce. |

## Why signed chapter packs instead of live Firestore reads

This is the one structural choice that shapes cost, security and the whole
Phase 4 design, so it is argued in full.

**The rejected option:** let the authenticated app query the `questions`
collection directly (filters by chapter, type, marks, difficulty …), the way a
typical Firestore app works.

**1. Cost scales with usage, not with publishing (C3).**
Firestore bills per document read. A single teacher opening a chapter of
1,000 questions — let alone composing a paper that previews dozens of items —
consumes thousands of document reads *per session*, every day, for every
active teacher. That bill grows linearly with engagement and never stops.
A chapter pack is **one Storage download per chapter per published version**:
a few cents once, reused offline forever. Content changes are rare (publish
cadence), so pack rebuilds are rare too. Exact figures belong in
`docs/cost-model.md` (task 1.18), but the shape of the curve is the decision:
fixed per publish, not per view.

**2. Offline is the product, not a feature (C1).**
Firestore's SDK cache still requires an initial network sync, evicts under
pressure, and makes "is my content there?" a per-query judgement call. A pack
is downloaded once, verified, ingested into Drift and *provably* local: the
Phase 4 exit gate (open a downloaded chapter in airplane mode) is trivially
satisfied by design rather than by cache luck.

**3. Publishers will not licence a readable question bank (C2).**
Making live reads work means the `questions` collection must be readable by
any authenticated app user. A single valid session could then walk the whole
bank — thousands of reads, scripted in an afternoon. Packs invert the surface:
the app receives one signed, entitlement-checked, short-lived download URL per
chapter it was granted, the manifest carries a SHA-256 checksum and an
Ed25519 signature (key in Secret Manager), and the local copy is encrypted per
ADR-0005. To be plain about the limits: a determined user can still photograph
or re-export a PDF — no scheme prevents that — but bulk, automated scraping of
the entire catalogue becomes an active attack on a signature-checked pipeline
with revocation lists and per-user trace markers (6.10, 2.11), not a script
against a query API.

**4. Simpler app, fewer indexes, faster queries.**
No question-collection rules, no composite indexes tuned for app queries, no
read-count budgeting. The app's filters run against local SQLite — Phase 4
requires filters to return in under 100 ms on 10,000 questions, which is a
local problem, not a network problem.

**5. Immutability gives versioning, deltas and audit for free (C6).**
A pack is immutable and versioned; the manifest list supports `since` deltas
(task 1.14), publishing is atomic, rollback is "point at the previous
version", and retired content goes onto a signed revocation list (2.11).
Mutable live data would need all of that rebuilt by hand.

**Trade-offs accepted:** a pack-building pipeline must exist (1.14); the app
must handle updates, deltas and revocation (4.6, 4.8); content never changes
mid-session — acceptable, because content changes go through review and
publish anyway; and Firestore is still the single source of truth for
authoring — packs are a *delivery* format, not a second database.

### Rejected delivery alternatives

| Alternative | Why rejected |
| --- | --- |
| Live Firestore reads | Cost per view (C3), weaker offline guarantee (C1), whole-bank readability (C2) — argued above |
| Custom REST/GraphQL API on Cloud Run | Still per-query cost and per-document authz, more infrastructure to secure and operate (C4), leaves the Firebase-only scope; packs already solve it |
| Static JSON on a CDN | No entitlement control per user or school, cache invalidation across versions, and public URLs conflict with takedown obligations (C2) |
| Firebase SDK offline persistence as the delivery mechanism | Keeps every question document inside the client's Firestore cache, which is exactly the readable surface publishers object to (C2), and gives no signature or revocation story |

## Consequences

**Easier:** predictable content-delivery cost; airplane-mode UX by construction;
one download instead of N queries; immutable versions give rollback, deltas and
audit; the `questions` collection can stay deny-all for app users (1.6), which
shrinks the Security Rules surface.

**Harder:** build and test the pack pipeline (checksum, signature, manifest,
delta — 1.14); the app grows a download manager, verifier and updater (4.6–4.8);
offline entitlement tokens with grace periods become necessary (4.9); publishers
must accept the trace-marker and revocation design (threat model, ADR-0005).

**Not solved here:** PDF fidelity and engine choice (ADR-0003), pack encryption
and its threat model (ADR-0005), and the real monthly numbers (1.18).

## References

- [`TODO.md`](../TODO.md) §4 (stack), §5 (research findings that shaped it), tasks 1.6, 1.14, 4.6–4.9, 6.10
- [`ARCHITECTURE.md`](../ARCHITECTURE.md) — context diagram and content flow
- Related ADRs: ADR-0003 (PDF engine), ADR-0005 (content protection), ADR-0006 (question schema)
