# aaroh (app)

Flutter client for Aaroh. Android-first (ADR-0001); other platforms are added
deliberately, not by default.

```sh
flutter pub get
flutter test
flutter run
```

Stack: Riverpod (state/DI), go_router (navigation), Drift (local storage —
arrives with task 1.x). See [`../docs/DECISIONS/0001-stack-and-defaults.md`](../docs/DECISIONS/0001-stack-and-defaults.md).
