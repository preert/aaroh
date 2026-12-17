# Security policy

## Reporting a vulnerability

Do **not** open a public issue. Use a private GitHub security advisory on this
repository (Security → Report a vulnerability), or contact the owner directly.
Expect an acknowledgement within a few working days.

> A dedicated security contact email is added here once the owner provides one
> (tracked as an open question in task 0.2's report).

## Secrets and sensitive files

Never commit, push or log:

- secrets, API keys, tokens, passwords
- `.env` files (`.env.example` placeholders only)
- keystores, `key.properties`, signing keys (`*.jks`, `*.keystore`, `*.p12`, `*.pem`)
- service-account JSON files
- `google-services.json` / `GoogleService-Info.plist`
- real phone numbers, OTP codes or user data

Enforcement is layered:

1. `.gitignore` blocks the file classes above.
2. `.githooks/pre-commit` runs `gitleaks git --staged` on every commit.
3. CI runs gitleaks over the whole repository on every PR and push.
4. `.gitleaksignore` entries must be exact findings (file + rule + line) with a
   comment-worthy justification — never a whole-file allowlist.

## Backend security posture

- **Security Rules default to deny.** Every rule change ships with emulator
  tests proving both the allowed and the denied case.
- The `questions` collection is never readable by app users; content reaches
  teachers only through signed chapter packs.
- App Check (Play Integrity) is enforced on callable Functions in stage and prod.
- Roles live in Firebase custom claims; cross-publisher access is denied by rule
  tests.
- Emulator suite is used for all rules and function testing — never the
  production project.

## Environment boundaries

| Environment | Use |
| --- | --- |
| Emulator suite | all automated tests, local development |
| dev Firebase project | shared integration work |
| stage Firebase project | pre-release verification |
| prod Firebase project | **off limits** without explicit owner approval |

Contributors must not create or change Firebase billing; budget alerts are the
owner's decision (TODO.md B4, 0.20).

## Dependencies and CI

Every PR runs: secret scan (gitleaks), dependency audit, lint and tests. Known
high-severity vulnerabilities block the merge until fixed or explicitly waived
with an issue link.

## Log hygiene

Never log API keys, tokens, phone numbers, OTP codes or ID tokens. Log scrubbing
tests are part of the session layer (task 3.9).
