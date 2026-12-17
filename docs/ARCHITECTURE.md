# Architecture

> Draft for Phase 0. The stack decisions below are recorded formally in
> [ADR-0001](DECISIONS/0001-stack-and-defaults.md) (task 0.4, proposed —
> awaiting owner approval). Update this document when an ADR changes a decision.

## Context

Aaroh lets a GSEB Std 12 teacher sign in with a phone number, browse a
publisher-approved question catalogue, compose a paper offline and export a
print-quality PDF in Gujarati or English.

```mermaid
flowchart LR
    T["GSEB Std 12 teacher<br/>(Android phone, 18+)"]
    ED["Publisher editors<br/>(browser)"]

    subgraph APP["Aaroh app — Flutter"]
        UI["UI: browse, compose, PDF"]
        DB["Drift (SQLite)<br/>downloaded chapter packs"]
    end

    subgraph FB["Firebase project (dev / stage / prod, Mumbai region)"]
        AUTH["Firebase Auth<br/>phone + OTP"]
        FS["Firestore<br/>content, metadata, users"]
        ST["Cloud Storage<br/>media + signed chapter packs"]
        FN["Cloud Functions (TypeScript)<br/>import, publish, pack build,<br/>entitlements, scheduled jobs"]
        HOST["Firebase Hosting<br/>admin panel (Next.js)"]
    end

    T -->|"sign-in, catalogue, compose"| UI
    UI -->|"OTP, profile"| AUTH
    UI -->|"small catalogue collections only"| FS
    UI -->|"one signed pack per chapter"| ST
    ST --> DB
    ED --> HOST
    HOST --> FN
    FN --> FS
    FN --> ST
```

**Why packs, not live question reads:** Firestore bills per document read.
Loading thousands of questions per teacher per chapter would cost real money and
need a network. One signed pack per chapter is a single download, works offline
and keeps content protected. Firestore remains the single source of truth for
editing; the app never reads the `questions` collection.

## Stack

| Layer | Choice | Notes |
| --- | --- | --- |
| App | Flutter (stable), Dart 3, Riverpod, go_router, Drift, WorkManager, gen_l10n | minSdk 26, targetSdk 36, `in.aartiq.aaroh` |
| Sign-in | Firebase Authentication, phone provider | custom claims carry roles and entitlements version |
| Data | Firestore (Mumbai), Cloud Storage, Cloud Functions (TypeScript) | Security Rules default to deny, tested in the emulator suite |
| Admin | Next.js + TypeScript on Firebase Hosting, TipTap + KaTeX | staff sign-in with MFA, Playwright tests |
| PDF | decided by Spikes A–D → ADR-0003 | leading candidate: HTML/CSS + KaTeX + Noto Gujarati via WebView print adapter |
| CI | GitHub Actions, Firebase emulator suite, gitleaks, dependency audit | required checks on `develop` and `main` |

Environments: one Firebase project each for **dev**, **stage** and **prod**.
Agents and contributors work against the emulator suite and the dev project only.

## Content flow

1. Editors author and review questions in the admin panel (Phase 2).
2. Publishing builds an immutable, versioned **chapter pack** per chapter and
   medium into Cloud Storage: SHA-256 checksum, Ed25519-signed manifest.
3. The app checks entitlements through a callable Function, downloads the pack
   with a short-lived signed URL, verifies checksum and signature, and ingests it
   into Drift for offline use (Phase 4).
4. Papers are composed and rendered to PDF entirely on-device (Phase 5–6).

## Repository layout

See the table in [`README.md`](../README.md). Cross-cutting Dart code lives in
`packages/` (`paper_core` and friends) so it can be tested without the app.

## Related decisions

| ADR | Topic | Task |
| --- | --- | --- |
| ADR-0001 | Stack and defaults, packs vs live reads | 0.4 |
| ADR-0002 | Name and IDs | 0.5 |
| ADR-0003 | PDF engine | 0.14 |
| ADR-0004 | Content digitization workflow | 0.16 |
| ADR-0005 | Content protection (pack encryption) | 0.17 |
| ADR-0006 | Question content schema | 1.2 |
| ADR-0007 | Auth delivery fallbacks | 3.1 |

Index and process: [`docs/DECISIONS/README.md`](DECISIONS/README.md).
