# Implementation Plan: Feature Logic — Notes, Alarm, Timer, Meds, and Events (Spec 008)

**Branch**: `feat/008-features-logic` (stacked on `feat/001-data-model`) | **Date**: 2026-11-23 | **Spec**: [spec.md](spec.md)

## Summary
Implement pure-Dart feature logic in `lib/data/features/` for all five WIJIT utilities — notes, alarms, timers, medications, and events (including yearly birthdays) — covering create, edit, delete, "what is due", unified `DueItemsSnapshot`, and automatic Spec 012 `AlarmScheduler` synchronization for alarms and medications, then wire optional `AlarmScheduler` support into `RepositoryAlarmViewModel` and `RepositoryMedsViewModel`.

## Technical Context
- **Language/Version:** Dart 3.12 / Flutter 3.44
- **Primary Dependencies:** None new (reuses Spec 001 repositories, `Clock` from `lib/domain/clock.dart`, and `AlarmScheduler` from `lib/platform/alarm_scheduler.dart`)
- **Testing:** `flutter test` with `FakeClock`, `FakeAlarmScheduler`, in-memory fakes, and `WijitDatabase.inMemory()`

## Constitution Check
| Rule | Status |
|---|---|
| I. Test-first | Pass: failing tests written first for every feature module |
| II. Pure domain core | Pass: all files in `lib/data/features/` are pure Dart (no Flutter/`dart:ui` imports), all time via `Clock` |
| III. Thin native bridge | Pass: Kotlin untouched; uses Dev 1's pure-Dart `AlarmScheduler` contract only |
| IV. Local and private | Pass: 100% local, zero network, verified by `data_privacy_test.dart` |
| V. Non-intrusive | Pass: only alarms and medications use `AlarmScheduler`; notes/timers/events stay quiet |
| VII. Simplicity and reuse | Pass: zero new dependencies; reuses Spec 001 repos + Spec 012 contract |

## Project Structure
```text
lib/data/features/
├── schedule_math.dart            # Pure daily/weekly occurrence math
├── notes_feature.dart            # Notes CRUD + pin + search
├── alarm_feature.dart            # Alarms CRUD + due + AlarmScheduler sync
├── timer_feature.dart            # Timers CRUD + start/pause/reset + due/complete
├── med_feature.dart              # Meds CRUD + dose-window due + AlarmScheduler sync
├── event_feature.dart            # Events/birthdays CRUD + upcoming + due
└── due_items_aggregator.dart     # DueItemsSnapshot, FeatureDueChecker, HardAlarmCoordinator

test/data/features/
├── schedule_math_test.dart
├── notes_and_timers_feature_test.dart
├── alarm_and_med_feature_test.dart
└── event_and_due_aggregator_test.dart
```
