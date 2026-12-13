# Implementation Plan: Local Data Model, Repositories, and Screen View-Models

**Branch**: `feat/001-data-model` | **Date**: 2026-11-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/001-data-model/spec.md`

## Summary

Deliver WIJIT's 100% local data layer and screen view-model contracts in staged checkpoints matching `docs/roles/dev3-data-features.md`:
1. **Checkpoint 1 (US1 — MVP):** Pure-Dart models, 8 repository interfaces covering all 9 draft tables, 8 in-memory fake repositories backed by reusable contract tests, and 6 abstract `ChangeNotifier` screen view-models with pre-seeded fakes (`hub`, `notes`, `alarm`, `timer`, `meds`, `events`) so Dev 2 and Assets 1 can start immediately.
2. **Checkpoint 2 (US2):** Drift SQLite schema for all 9 tables (`reminders`, `reminder_instances`, `deferred_queue`, `notes`, `timers`, `meds`, `events`, `quiet_apps`, `settings`) and drift repository implementations verified by the exact same contract tests on an in-memory SQLite database.
3. **Checkpoint 3 (US3):** Repository-backed view-models implementing the exact same 6 view-model contracts with zero changes to screen widgets.
4. **Checkpoint 5 (US4):** Two-engine database sharing via a single WAL-mode SQLite file (`journal_mode = WAL`, `busy_timeout = 5000`, `foreign_keys = ON`, short transactions) verified across two independent connections and across app restarts.

## Technical Context

**Language/Version**: Dart 3.12 / Flutter 3.44

**Primary Dependencies**: None new. Already in `pubspec.yaml`: `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, dev deps `drift_dev`, `build_runner`.

**Storage**: Local SQLite via `drift` (Checkpoint 2+); pure-Dart in-memory collections for fakes (Checkpoint 1). 100% local, zero network.

**Testing**: `flutter test` (pure-Dart purity checks, reusable repository contract test runners for both in-memory fakes and `NativeDatabase.memory()`, `ChangeNotifier` view-model tests using `FakeClock`, and two-connection WAL concurrency/restart tests).

**Target Platform**: Android (pure-Dart tests run on host JVM-free Dart VM with no device; restart check verified on emulator/phone in Checkpoint 5).

**Project Type**: mobile-app (Flutter data + MVVM view-model layers)

**Performance Goals**: All unit and in-memory contract tests complete in under 5 seconds; individual repository queries stay simple and indexed for sub-50 ms reads on device.

**Constraints**: Zero Flutter/platform imports in `lib/data/` contracts/models/fakes (Constitution II); zero persistence of foreground-app observation history (Constitution IV); retract window clamped/validated to 8–12 s (Constitution V); no new dependencies without plan justification (Constitution VII); never hand-edit `*.g.dart`.

**Scale/Scope**: 9 entities/tables, 8 repository interfaces + fakes + drift impls, 6 screen view-model contracts + fakes + real impls.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Rule | Status |
|---|---|
| I. Test-first | Pass: every task writes failing tests first and runs reusable contract suites |
| II. Pure domain core | Pass: `lib/data/models/`, `lib/data/repositories/`, and `lib/data/fakes/` are pure Dart (enforced by `test/data/data_purity_test.dart`); time comes from explicit `DateTime` / injected `Clock` |
| III. Thin native bridge | Pass: no Android/Kotlin code touched |
| IV. Local and private | Pass: 100% local storage; `deferred_queue` stores only `SuppressionReason` enum, never `foregroundPackage` |
| V. Non-intrusive overlay | Pass: `AppSettings` validates `retractSeconds` within 8–12 s |
| VI. Progressive permissions | Pass: no permission requests; background mode is opt-in and tracked natively by `ContextGate` (removed from SQLite in schema v3) |
| VII. Simplicity and reuse | Pass: zero new dependencies; reuses `Clock` (`lib/domain/clock.dart`) and `OverlayCorner` (`lib/platform/overlay_request.dart`) |
| VIII. Course widgets | Pass: Dev 3 touches only `*_view_model.dart`; `HubViewModel.quickReminders` feeds Assets 1's graded quick-reminder bar cleanly |

Post-design re-check: passes all 8 rules with no violations.

## Project Structure

### Documentation (this feature)

```text
specs/001-data-model/
├── spec.md
├── checklists/requirements.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/data-and-view-models.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/data/
├── data.dart                                    # pure-Dart barrel export (models, interfaces, fakes)
├── models/
│   ├── reminder.dart                            # Reminder, ReminderDraft, ReminderInstance, enums
│   ├── deferred_nudge.dart                      # DeferredNudge, DeferredNudgeDraft, SuppressionReason
│   ├── quiet_app.dart                           # QuietApp
│   ├── app_settings.dart                        # AppSettings
│   ├── note.dart                                # Note, NoteDraft
│   ├── timer_entry.dart                         # TimerEntry, TimerEntryDraft, TimerStatus
│   ├── medication.dart                          # Medication, MedicationDraft
│   └── schedule_event.dart                      # ScheduleEvent, ScheduleEventDraft (+ yearly helper)
├── repositories/
│   ├── reminder_repository.dart
│   ├── deferred_queue_repository.dart
│   ├── quiet_apps_repository.dart
│   ├── settings_repository.dart
│   ├── note_repository.dart
│   ├── timer_repository.dart
│   ├── med_repository.dart
│   └── event_repository.dart
├── fakes/
│   ├── in_memory_reminder_repository.dart
│   ├── in_memory_deferred_queue_repository.dart
│   ├── in_memory_quiet_apps_repository.dart
│   ├── in_memory_settings_repository.dart
│   ├── in_memory_note_repository.dart
│   ├── in_memory_timer_repository.dart
│   ├── in_memory_med_repository.dart
│   └── in_memory_event_repository.dart
└── db/                                          # Checkpoint 2 (drift tables, WijitDatabase, Drift*Repository)

lib/ui/
├── hub/hub_view_model.dart                      # HubViewModel + FakeHubViewModel (+ real in CP3)
├── notes/notes_view_model.dart                  # NotesViewModel + FakeNotesViewModel (+ real in CP3)
├── alarm/alarm_view_model.dart                  # AlarmViewModel + FakeAlarmViewModel (+ real in CP3)
├── timer/timer_view_model.dart                  # TimerViewModel + FakeTimerViewModel (+ real in CP3)
├── meds/meds_view_model.dart                    # MedsViewModel + FakeMedsViewModel (+ real in CP3)
└── events/events_view_model.dart                # EventsViewModel + FakeEventsViewModel (+ real in CP3)

test/data/
├── data_purity_test.dart
├── models/                                      # model validation, equality, yearly recurrence tests
├── contracts/                                   # reusable repository contract test suites (shared CP1 & CP2)
└── fakes/                                       # runs contract suites against all 8 in-memory fakes

test/ui/
├── hub/hub_view_model_test.dart
├── notes/notes_view_model_test.dart
├── alarm/alarm_view_model_test.dart
├── timer/timer_view_model_test.dart
├── meds/meds_view_model_test.dart
└── events/events_view_model_test.dart
```

**Structure Decision**: Strictly obeys Dev 3's folder ownership in `CONTRIBUTING.md` and `docs/roles/dev3-data-features.md` (`lib/data/`, `test/data/`, and `*_view_model.dart` under `lib/ui/` with matching tests under `test/ui/`). Never touches `android/`, `lib/platform/`, `lib/domain/`, or Assets 1 screen widgets.

## Complexity Tracking

No constitution violations.
