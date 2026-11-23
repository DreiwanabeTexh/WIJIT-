# Verification: Local Data Model, Repositories & View-Models (Spec 001)

**Date:** 2026-11-23 · **Branch:** `feat/001-data-model` · **Owner:** Dev 3

## Automated Verification (Host Dart VM — No Device Required)

| Check | Suite / Command | Result |
|---|---|---|
| Static analysis | `dart analyze` | Pass (0 issues) |
| Pure-Dart purity (Constitution II) | `test/data/data_purity_test.dart` (37 files checked: models, repo interfaces, fakes, `wijit_data.dart`, `lib/data/db/` except `local_database_opener.dart`) | Pass |
| Local-only privacy audit (Constitution IV) | `test/data/data_privacy_test.dart` (inspects `sqlite_master` + `PRAGMA table_info` across all 9 tables for 0 foreground-app columns; asserts `PRAGMA foreign_keys = 1`; scans `lib/data/` + `*_view_model.dart` for 0 network/analytics imports) | Pass |
| Model validation & leap-day birthdays | `test/data/models/core_models_test.dart`, `feature_models_test.dart` | Pass |
| Repository parity (Fakes vs. Drift SQLite) | Shared contract runners (`core_repository_contracts.dart`, `feature_repository_contracts.dart`) run against all 8 `InMemory*Repository` fakes AND all 8 `Drift*Repository` classes on `WijitDatabase.inMemory()` | Pass |
| Two-engine WAL concurrency & restart survival | `test/data/db/database_concurrency_test.dart` — opens two independent `WijitDatabase.forFile(file)` handles on one temp `.sqlite` file, asserts `PRAGMA journal_mode = wal`, tests UI → BG & BG → UI visibility, runs 20 concurrent interleaved writes via `Future.wait` with 0 lock errors, closes both handles, reopens a fresh handle, and verifies all 9 tables survive intact | Pass |
| View-model parity (Fake vs. Real Drift) | All 7 view-model suites (`hub`, `notes`, `alarm`, `timer`, `meds`, `events`, `quiet_apps`) run shared behavioral contracts against both `Fake*ViewModel` and `Repository*ViewModel` backed by `WijitDatabase.inMemory()` | Pass |
| Full project suite | `flutter test` | Pass (all tests green) |

## Not Yet Verified on a Physical Phone / Emulator (Honest List — Checkpoint 5)

- **On-device force-close + relaunch survival:** No Android emulator or USB phone (`adb`) was connected in this dev environment. A dev-only probe (`tool/data_debug.dart`) is committed so Dev 3 or Dev 1 can run `flutter run -d <device-id> -t tool/data_debug.dart`, write records, force-close the app, relaunch, and confirm survival on Android.
- **Final `lib/main.dart` & `backgroundMain` wiring:** Owned by Dev 1 (`docs/roles/dev1-native-overlay.md`) once Assets 1's screens and Dev 2's scheduler merge. Checkpoint 5 remains unchecked in `docs/roles/dev3-data-features.md` until the real app (not just automated SQLite file tests) is verified surviving a restart on a device.
