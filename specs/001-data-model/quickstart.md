# Quickstart: Validating Spec 001 (Data Model, Repositories & View-Models)

## Prerequisites
- Flutter 3.44+ / Dart 3.12+ installed (`docs/SETUP.md`).
- Dependencies fetched: `flutter pub get`.

## Checkpoint 1 Validation (Fakes First — No Device Required)

Run static analysis and the full unit test suite:

```bash
dart analyze
flutter test
```

Targeted suites:
```bash
# Purity check: zero Flutter/dart:ui imports in lib/data/ contracts, models & fakes
flutter test test/data/data_purity_test.dart

# All repository contract tests against in-memory fakes
flutter test test/data/

# All 6 screen fake view-model tests
flutter test test/ui/
```

Expected outcomes:
- `dart analyze` reports `No issues found!`.
- Every purity test passes (safe for Dev 2's `lib/domain/`).
- Every repository contract test and fake view-model test passes in under 5 seconds with zero device or emulator needed.

## Checkpoint 2 Validation (Drift Schema — Upcoming)

After defining drift tables and running codegen:
```bash
dart run build_runner build --delete-conflicting-outputs
dart analyze
flutter test test/data/
```
Expected outcome: the exact same contract test runners pass against `Drift*Repository` on `NativeDatabase.memory()`.

## Checkpoint 3 & 5 Validation (Real View-Models & Cross-Engine / Restart — Upcoming)

- Automated: two independent `WijitDatabase` handles against a shared temporary WAL SQLite file confirm cross-engine visibility and restart persistence (`flutter test test/data/database_concurrency_test.dart`).
- Device/emulator (Checkpoint 5): create a reminder/note/timer/med/event, force-close the app, relaunch, and verify all records persist.
