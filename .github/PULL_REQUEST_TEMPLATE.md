<!-- One task per PR. See docs/TODO.md §2.1 and docs/GIT_WORKFLOW.md. -->

## Task

Refs: <!-- TODO task id, e.g. 0.1 -->

## What changed

<!-- Short description; link the task's acceptance criteria. -->

## Evidence

<!-- Paste the exact commands and their result lines (docs/TODO.md §2.3). -->

```
$ <command>
<summary line>
```

## Checklist

- [ ] One task only; scope matches the TODO.md task line
- [ ] Tests written first or alongside, and green (output pasted above)
- [ ] `dart format` / `flutter analyze` (app) and lint+test of every touched package green
- [ ] `scripts/test-commit-msg-hook.sh` green
- [ ] `gitleaks dir . --redact` clean (or only allowlisted findings)
- [ ] CHANGELOG.md `[Unreleased]` line added
- [ ] Docs from TODO.md §2.4 updated (or "not applicable" stated)
- [ ] No secrets, `.env`, keystores, service accounts or `google-services.json`
