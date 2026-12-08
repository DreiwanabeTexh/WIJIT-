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

## Verified on a physical phone (Dev 1, 2026-11-23; Android 15, arm64)

- **Restart survival (probe):** `tool/data_debug.dart` on a clean install showed the 3 seeded defaults and nothing else. After "Write test records" it showed Notes 1, Deferred nudges 1, Quiet apps 1 and the corner flipped from `bottomRight` to `bottomLeft`. The app was force-stopped (no process left), relaunched, and all four values were unchanged.
- **Real app on the real repositories:** `lib/main.dart` and `backgroundMain()` both call `openAppData()` (`lib/app_data.dart`): open the shared WAL database, seed defaults on first run, re-arm stored hard alarms and medication doses with the native scheduler, and keep them armed when one rings. On the phone the real app created `wijit.sqlite` (+ `-wal`, `-shm`) in its private folder with no data error logged; with background mode on, the headless engine opened the same database (`BG_DATA ready`) and did so again after a force-stop and relaunch (the service restarts itself). No crashes.
- **Automated:** `test/app_data_test.dart` (3 tests): defaults seeded once even when started twice, a database failure returns null instead of throwing, a lost future alarm is re-armed on startup.

## Addendum: schema v3 (pre-beta, 2026-12-09)

- The database now has **10 tables**, including `med_dose_logs` (added in schema v2). The "all 9 tables" checks above predate it.
- Schema v3 purges two dead legacy settings rows, `background_mode_enabled` and `hard_reminders_bypass_dnd`, on upgrade (background mode lives natively in ContextGate; hard reminders always bypass DND).

## Not verified

- A repeating alarm or medication dose actually re-arming after it rings on the phone (covered by unit tests with the fake scheduler; no screen creates alarms yet).
- Other phone makers and Android versions.

