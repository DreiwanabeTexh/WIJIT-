# Tasks: Local Data Model, Repositories, and Screen View-Models (Spec 001)

**Input**: Design documents from `/specs/001-data-model/`
**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, `contracts/data-and-view-models.md`, `quickstart.md`

**Tests**: Required by Constitution I (Test-first). Every task writes the failing test first, watches it fail for the right reason, then implements the minimum code to pass.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: User story label (`[US1]` = Checkpoint 1 Fakes First, `[US2]` = Checkpoint 2 Drift Schema, `[US3]` = Checkpoint 3 Real View-Models, `[US4]` = Checkpoint 5 Cross-Engine + Restart)

---

## Phase 1: Setup

- [x] T001 Verify baseline (`dart analyze` clean, `flutter test` green) and create branch `feat/001-data-model`

---

## Phase 2: Foundational Pure-Dart Models (Blocking for all stories)

> **NOTE**: Write model unit tests FIRST and watch them fail before writing each model.

- [x] T002 [P] Write failing model tests for `Reminder`, `ReminderInstance`, `DeferredNudge`, `QuietApp`, and `AppSettings` in `test/data/models/core_models_test.dart`
- [x] T003 [P] Write failing model tests for `Note`, `TimerEntry`, `Medication`, and `ScheduleEvent` (including Feb 29 leap-year birthday recurrence) in `test/data/models/feature_models_test.dart`
- [x] T004 [P] Implement `Reminder`, `ReminderDraft`, `ReminderInstance`, `ReminderInstanceDraft`, and enums enforcing constraints per `data-model.md` (`Reminder.id`, `Reminder.title`, `Reminder.kind`, `Reminder.priority`, `Reminder.scheduleType`, `Reminder.intervalMinutes`, `Reminder.timeOfDayMinutes`, `Reminder.repeatDays`, `Reminder.scheduledAt`, `ReminderInstance.id`, `ReminderInstance.reminderId`, `ReminderInstance.status`, `ReminderInstance.snoozedUntil`) in `lib/data/models/reminder.dart`
- [x] T005 [P] Implement `DeferredNudge`, `DeferredNudgeDraft`, `SuppressionReason`, and `DeferredNudgeStatus` enforcing constraints per `data-model.md` (`DeferredNudge.id`, `DeferredNudge.reminderId`, `DeferredNudge.title`, `DeferredNudge.reason`, `DeferredNudge.status`, `DeferredNudge.expiresAt`) in `lib/data/models/deferred_nudge.dart`
- [x] T006 [P] Implement `QuietApp` and `AppSettings` enforcing constraints per `data-model.md` (`QuietApp.packageName`, `QuietApp.displayName`, `AppSettings.overlayCorner`, `AppSettings.retractSeconds`, `AppSettings.defaultSnoozeMinutes`, `AppSettings.hardRemindersBypassDnd`, `AppSettings.backgroundModeEnabled`) in `lib/data/models/quiet_app.dart` and `lib/data/models/app_settings.dart`
- [x] T007 [P] Implement `Note` and `TimerEntry` models enforcing constraints per `data-model.md` (`Note.id`, `Note.title`, `Note.isPinned`, `TimerEntry.id`, `TimerEntry.label`, `TimerEntry.durationSeconds`, `TimerEntry.remainingSeconds`, `TimerEntry.status`, `TimerEntry.endsAt`) in `lib/data/models/note.dart` and `lib/data/models/timer_entry.dart`
- [x] T008 [P] Implement `Medication` and `ScheduleEvent` (including `nextOccurrenceOnOrAfter`) enforcing constraints per `data-model.md` (`Medication.id`, `Medication.name`, `Medication.dosage`, `Medication.scheduleMinutesOfDay`, `Medication.repeatDays`, `ScheduleEvent.id`, `ScheduleEvent.title`, `ScheduleEvent.isBirthday`, `ScheduleEvent.recurYearly`, `ScheduleEvent.remindBeforeMinutes`) in `lib/data/models/medication.dart` and `lib/data/models/schedule_event.dart`

**Checkpoint**: All 9 pure-Dart model entities exist, validate constraints, and pass model tests.

---

## Phase 3: User Story 1 - Unblock Dev 2 and Assets 1 with In-Memory Fakes First (Priority: P1) 🎯 MVP (Checkpoint 1)

**Goal**: Deliver all 8 pure-Dart repository interfaces with in-memory fakes, reusable repository contract test suites, purity verification, and all 6 abstract screen view-models with pre-seeded fakes (`hub`, `notes`, `alarm`, `timer`, `meds`, `events`).

**Independent Test**: `dart analyze` is clean and `flutter test` passes all purity tests, repository contract tests against all 8 fakes, and all 6 screen view-model test suites with no device required.

### Repository Contracts & In-Memory Fakes (for Dev 2 & Dev 3)

- [x] T009 [P] [US1] Write failing reusable contract tests + in-memory fake test entrypoints for `ReminderRepository`, `DeferredQueueRepository`, `QuietAppsRepository`, and `SettingsRepository` in `test/data/contracts/core_repository_contracts.dart` and `test/data/fakes/in_memory_core_repositories_test.dart`
- [x] T010 [P] [US1] Write failing reusable contract tests + in-memory fake test entrypoints for `NoteRepository`, `TimerRepository`, `MedRepository`, and `EventRepository` in `test/data/contracts/feature_repository_contracts.dart` and `test/data/fakes/in_memory_feature_repositories_test.dart`
- [x] T011 [P] [US1] Define `ReminderRepository`, `DeferredQueueRepository`, `QuietAppsRepository`, and `SettingsRepository` interfaces in `lib/data/repositories/` and implement `InMemoryReminderRepository`, `InMemoryDeferredQueueRepository`, `InMemoryQuietAppsRepository`, and `InMemorySettingsRepository` in `lib/data/fakes/`
- [x] T012 [P] [US1] Define `NoteRepository`, `TimerRepository`, `MedRepository`, and `EventRepository` interfaces in `lib/data/repositories/` and implement `InMemoryNoteRepository`, `InMemoryTimerRepository`, `InMemoryMedRepository`, and `InMemoryEventRepository` in `lib/data/fakes/`
- [x] T013 [US1] Export all models, repository interfaces, and in-memory fakes from `lib/data/data.dart` and write pure-Dart purity test (zero `package:flutter` / `dart:ui` imports across `lib/data/`) in `test/data/data_purity_test.dart`

### Screen View-Model Contracts & Fake View-Models (for Assets 1)

- [x] T014 [P] [US1] Write failing tests for `HubViewModel` / `FakeHubViewModel` and `NotesViewModel` / `FakeNotesViewModel` in `test/ui/hub/hub_view_model_test.dart` and `test/ui/notes/notes_view_model_test.dart`
- [x] T015 [P] [US1] Write failing tests for `AlarmViewModel` / `FakeAlarmViewModel` and `TimerViewModel` / `FakeTimerViewModel` in `test/ui/alarm/alarm_view_model_test.dart` and `test/ui/timer/timer_view_model_test.dart`
- [x] T016 [P] [US1] Write failing tests for `MedsViewModel` / `FakeMedsViewModel` and `EventsViewModel` / `FakeEventsViewModel` in `test/ui/meds/meds_view_model_test.dart` and `test/ui/events/events_view_model_test.dart`
- [x] T017 [P] [US1] Implement `HubViewModel` + `FakeHubViewModel` in `lib/ui/hub/hub_view_model.dart` and `NotesViewModel` + `FakeNotesViewModel` in `lib/ui/notes/notes_view_model.dart`
- [x] T018 [P] [US1] Implement `AlarmViewModel` + `FakeAlarmViewModel` in `lib/ui/alarm/alarm_view_model.dart` and `TimerViewModel` + `FakeTimerViewModel` in `lib/ui/timer/timer_view_model.dart`
- [x] T019 [P] [US1] Implement `MedsViewModel` + `FakeMedsViewModel` in `lib/ui/meds/meds_view_model.dart` and `EventsViewModel` + `FakeEventsViewModel` in `lib/ui/events/events_view_model.dart`
- [x] T020 [US1] Run `dart format .`, `dart analyze`, and full `flutter test`; tick Checkpoint 1 in `docs/roles/dev3-data-features.md` and mark Spec 001 `[~]` in `ROADMAP.md`

**Checkpoint 1**: Dev 2 and Assets 1 are unblocked. Stop here for team contract review before locking drift schema in Phase 4.

---

## Phase 4: User Story 2 - Local Drift Schema & Repositories (Priority: P2) (Checkpoint 2)

**Goal**: Implement drift tables for all 9 entities and drift repositories passing the exact same contract test suites on an in-memory SQLite DB.

**Independent Test**: `flutter test test/data/` runs the shared contract suites against every `Drift*Repository` backed by `NativeDatabase.memory()`.

- [x] T021 [US2] Write failing drift contract test entrypoints in `test/data/db/drift_repositories_test.dart` invoking `core_repository_contracts.dart` and `feature_repository_contracts.dart`
- [x] T022 [US2] Define all 9 drift tables (`reminders`, `reminder_instances`, `deferred_queue`, `notes`, `timers`, `meds`, `events`, `quiet_apps`, `settings`) and `WijitDatabase` (with WAL / `busy_timeout = 5000` / `foreign_keys = ON` setup) in `lib/data/db/wijit_database.dart` and run `dart run build_runner build --delete-conflicting-outputs`
- [x] T023 [P] [US2] Implement `DriftReminderRepository`, `DriftDeferredQueueRepository`, `DriftQuietAppsRepository`, and `DriftSettingsRepository` in `lib/data/db/`
- [x] T024 [P] [US2] Implement `DriftNoteRepository`, `DriftTimerRepository`, `DriftMedRepository`, and `DriftEventRepository` in `lib/data/db/`
- [x] T025 [US2] Verify all contract tests pass on in-memory drift DB, run `dart analyze` and `flutter test`, and tick Checkpoint 2 in `docs/roles/dev3-data-features.md`

---

## Phase 5: User Story 3 - Real Repository-Backed View-Models (Priority: P2) (Checkpoint 3)

**Goal**: Implement real repository-backed view-models exposing the exact same 6 view-model interfaces as the fakes.

**Independent Test**: Shared view-model tests pass for both `Fake*ViewModel` and repository-backed implementations.

- [x] T026 [P] [US3] Parameterize view-model tests across fake and repository-backed implementations in `test/ui/*/*_view_model_test.dart`
- [x] T027 [P] [US3] Implement repository-backed `HubViewModel`, `NotesViewModel`, `AlarmViewModel`, `TimerViewModel`, `MedsViewModel`, `EventsViewModel`, and `QuietAppsViewModel` (Spec 013) in `lib/ui/*/*_view_model.dart`
- [x] T028 [US3] Verify all tests and `dart analyze` pass, and tick Checkpoint 3 in `docs/roles/dev3-data-features.md`

---

## Phase 6: User Story 4 - Cross-Engine Sharing & Restart Survival (Priority: P3) (Checkpoint 5)

**Goal**: Prove safe concurrent sharing between two `WijitDatabase` handles on the same WAL file (UI + `backgroundMain` engines) and restart survival on device/emulator.

**Independent Test**: Automated two-connection WAL test passes plus recorded emulator/device restart check in `specs/001-data-model/verification.md`.

- [x] T029 [US4] Write failing two-connection WAL visibility & close/reopen restart test in `test/data/db/database_concurrency_test.dart` and add `openLocalWijitDatabase()` in `lib/data/db/local_database_opener.dart`
- [ ] T030 [US4] Wire real repositories into app startup (coordinating with Dev 1/Assets 1 on `lib/main.dart`), verify restart survival on emulator/device, record results in `specs/001-data-model/verification.md`, and tick Checkpoint 5 + `ROADMAP.md` Spec 001

---

## Dependencies & Execution Order

- **Phase 2 (Models)** → blocks **Phase 3 (US1 / Checkpoint 1)**
- **Phase 3 (US1 / Checkpoint 1)** → unblocks Dev 2 (Specs 002, 006) and Assets 1 (Specs 007, 008 screens); review gate before Phase 4
- **Phase 4 (US2 / Checkpoint 2)** → depends on Phase 3 contract tests and team feedback
- **Phase 5 (US3 / Checkpoint 3)** → depends on Phase 3 interfaces (can be tested against in-memory or drift repos)
- **Phase 6 (US4 / Checkpoint 5)** → depends on Phase 4 + Phase 5

## Implementation Strategy

- **MVP First**: Complete Phases 1–3 (**Checkpoint 1 — Fakes First**) now, commit cleanly per task/group, verify `dart format`, `dart analyze`, and full `flutter test`, and hand off to Dev 2 and Assets 1 for review.
