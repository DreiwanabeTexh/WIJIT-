# Tasks: Feature Logic — Notes, Alarm, Timer, Meds, and Events (Spec 008)

**Input**: Design documents from `/specs/008-features-logic/`
**Tests**: Mandatory (Constitution I — write failing tests first, watch RED, implement minimal code, watch GREEN).

## Phase 1: Schedule Math & Core Feature Tests (RED first)

- [ ] T001 [P] [US2] Write failing tests for daily/weekly next & most-recent occurrence math (including midnight rollover and weekday wraparound) in `test/data/features/schedule_math_test.dart`
- [ ] T002 [P] [US1] [US3] Write failing tests for `NotesFeature` (create, edit, pin, search, delete) and `TimerFeature` (create, edit, start, pause, resume, reset, live remaining, due, completeDueTimers, delete) in `test/data/features/notes_and_timers_feature_test.dart`
- [ ] T003 [P] [US2] [US4] Write failing tests for `AlarmFeature` and `MedFeature` (create, edit, toggle, delete, dose-window due checks, `markTaken` suppression, non-colliding `AlarmScheduler` sync, `rang` re-arm, `reconcileAll`) in `test/data/features/alarm_and_med_feature_test.dart`
- [ ] T004 [P] [US5] Write failing tests for `EventFeature` (one-off, yearly & Feb 29 birthdays, upcoming, due), `FeatureDueChecker` (`DueItemsSnapshot`), and `HardAlarmCoordinator` in `test/data/features/event_and_due_aggregator_test.dart`

## Phase 2: Pure-Dart Feature Logic Implementation (GREEN)

- [ ] T005 [US2] Implement `nextDailyOrWeeklyOccurrence` and `mostRecentDailyOrWeeklyOccurrence` in `lib/data/features/schedule_math.dart`
- [ ] T006 [P] [US1] Implement `NotesFeature` in `lib/data/features/notes_feature.dart`
- [ ] T007 [P] [US3] Implement `TimerFeature` in `lib/data/features/timer_feature.dart`
- [ ] T008 [P] [US2] Implement `AlarmFeature` with optional `AlarmScheduler` sync in `lib/data/features/alarm_feature.dart`
- [ ] T009 [P] [US4] Implement `MedFeature` and `DueMedicationDose` (citing `data-model.md` `DueMedicationDose.medication`, `DueMedicationDose.doseIndex`, `DueMedicationDose.scheduledFor`) with optional `AlarmScheduler` sync in `lib/data/features/med_feature.dart`
- [ ] T010 [P] [US5] Implement `EventFeature` in `lib/data/features/event_feature.dart`
- [ ] T011 [US5] Implement `DueItemsSnapshot`, `FeatureDueChecker`, and `HardAlarmCoordinator` in `lib/data/features/due_items_aggregator.dart` and export features from `lib/data/data.dart`

## Phase 3: View-Model Alarm Sync Integration & Polish

- [ ] T012 Wire optional `AlarmScheduler` support into `RepositoryAlarmViewModel` (`lib/ui/alarm/alarm_view_model.dart`) and `RepositoryMedsViewModel` (`lib/ui/meds/meds_view_model.dart`) with tests in `test/ui/alarm/alarm_view_model_test.dart` and `test/ui/meds/meds_view_model_test.dart`
- [ ] T013 Extend `test/data/data_purity_test.dart` to verify `lib/data/features/` has zero Flutter/`dart:ui` imports; run `dart format`, `dart analyze`, and full `flutter test`; tick Checkpoint 4 in `docs/roles/dev3-data-features.md` and update `ROADMAP.md`
