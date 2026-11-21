# Research: Local Data Model, Repositories, and Two-Engine Sharing (Spec 001)

**Date**: 2026-11-22 | **Branch**: `feat/001-data-model` | **Owner**: Dev 3

## 1. Two FlutterEngines Sharing One SQLite Database

### Context
Spec 011 (`OjoService`) runs a headless `FlutterEngine` (`backgroundMain` in `lib/background/background_entrypoint.dart`) in the **same Android OS process** as the main app `FlutterEngine` (`main()` in `lib/main.dart`). Both engines need read/write access to WIJIT's local SQLite database:
- The UI engine writes reminders, alarms, notes, timers, medications, events, Quiet Apps, and settings, and reads/dismisses the deferred queue.
- The background engine reads reminders, Quiet Apps, and settings, records `reminder_instances`, and writes/resurfaces `deferred_queue` entries.

Critically, the two engines have **independent lifecycles**:
- The user may swipe the app out of recents (destroying the UI engine) while `backgroundMain` stays alive.
- Background mode is opt-in (Spec 011 FR-008): `backgroundMain` may be off, started later, or stopped while the UI engine stays alive.

### Decision
**Open the same SQLite file (`<appDocumentsDir>/wijit.sqlite`) independently from each engine using SQLite Write-Ahead Logging (WAL) mode (`PRAGMA journal_mode = WAL`), a 5-second busy timeout (`PRAGMA busy_timeout = 5000`), foreign keys enabled (`PRAGMA foreign_keys = ON`), short transactions, and `Future`-based repository reads.**

### Rationale
- **Decoupled engine lifetimes:** Neither engine owns a shared isolate that would vanish when the Activity is swiped away or when background mode is turned off. Either engine can start, stop, or crash independently without breaking the other's database handle.
- **Safe same-process concurrency:** SQLite WAL allows concurrent readers and serialized short writers safely across multiple connections to the same file in one process; `busy_timeout = 5000` handles transient write contention transparently instead of throwing `SQLITE_BUSY`.
- **Zero extra dependencies:** Uses `drift`, `sqlite3_flutter_libs`, `path_provider`, and `path` already present in `pubspec.yaml` (Constitution VII).
- **Directly testable without a device:** Automated tests can open two independent `WijitDatabase` instances against the same temporary `.sqlite` file, write via connection A, read via connection B, close both, reopen connection C, and prove cross-engine visibility and restart persistence.
- **Matches the existing MVVM pattern:** View-models already refresh on screen entry, local mutations, and `AppLifecycleState.resumed` (matching `PermissionViewModel.onResumed()` in `lib/main.dart`), so we do not rely on drift's in-instance `watch*()` reactive stream invalidation across engines.

### Alternatives Considered
1. **Shared `DriftIsolate` registered via `IsolateNameServer` (`dart:ui`):**
   - *Pros:* Automatic cross-engine `watch*()` stream notifications.
   - *Cons:* Requires coordinating isolate ownership and recovery across two independent engine lifecycles (if the UI engine spawns the isolate and is destroyed by recents swipe, or if `backgroundMain` spawns it and the user toggles background mode off). Also introduces a `dart:ui` dependency into DB bootstrap. Deferred unless Dev 2 or Assets 1 specifically require cross-engine live streams.
2. **Single-engine routing over MethodChannel / platform IPC:**
   - *Cons:* Violates Constitution III (thin native bridge) and adds significant serialization glue.

## 2. Pure Dart Boundary for `lib/data/` Contracts (Constitution II)

### Decision
Keep all data models (`lib/data/models/`), repository interfaces (`lib/data/repositories/`), and in-memory fakes (`lib/data/fakes/`) **100% pure Dart** with zero `package:flutter` or `dart:ui` imports. Reuse the existing pure-Dart `OverlayCorner` enum from `lib/platform/overlay_request.dart` and `Clock` from `lib/domain/clock.dart`.

### Rationale
- Dev 2's pure-Dart domain layer (`lib/domain/`) imports `ReminderRepository`, `DeferredQueueRepository`, `QuietAppsRepository`, `SettingsRepository`, and their models directly.
- Mirroring `test/platform/platform_purity_test.dart`, we add `test/data/data_purity_test.dart` so no Flutter import can ever slip into `lib/data/` contracts or fakes.
- Using `int` auto-increment IDs (database auto-increment in drift, incrementing integer counter in fakes) avoids adding a `uuid` package (Constitution VII).

## 3. Unified Reminders vs. Feature Tables

### Decision
Store alarms as `Reminder` rows with `kind = ReminderKind.alarm` and `priority = ReminderPriority.hard` inside the `reminders` table, keeping the exact 9 tables defined in `docs/ARCHITECTURE.md` (`reminders`, `reminder_instances`, `deferred_queue`, `notes`, `timers`, `meds`, `events`, `quiet_apps`, `settings`). Include optional `sourceType` / `sourceId` fields on `Reminder` so Spec 008 feature logic can optionally link meds, events, or timers into `reminders` if Dev 2 wants a single scheduler input.

### Rationale
- Keeps the schema aligned with `docs/ARCHITECTURE.md` (9 tables, no 10th `alarms` table).
- Keeps the contract flexible while Dev 2 and Assets 1 review Checkpoint 1: `AlarmViewModel` filters `ReminderRepository.getByKind(ReminderKind.alarm)`, and `Meds`/`Events`/`Timers` remain cleanly modeled in their own repositories while still linkable to `reminders`.

## 4. Transition Strategy (Fakes → Drift → Real View-Models)

### Decision
1. Write **shared contract test runners** in `test/data/contracts/` parameterized by a repository factory (`Future<Repo> Function()`). Run them against `InMemory*Repository` in Checkpoint 1, then run the exact same runners against `Drift*Repository` on `NativeDatabase.memory()` in Checkpoint 2.
2. Define each screen's view-model as an `abstract class <Screen>ViewModel extends ChangeNotifier` in `lib/ui/<screen>/<screen>_view_model.dart`, with `Fake<Screen>ViewModel` implementing it in Checkpoint 1 and a repository-backed implementation replacing it in Checkpoint 3 using the identical interface and shared behavioral tests.

### Rationale
- Guarantees identical behavior before and after swapping fakes for drift.
- Makes any interface adjustments requested by Dev 2 or Assets 1 localized and immediately verified across both fakes and real implementations.
