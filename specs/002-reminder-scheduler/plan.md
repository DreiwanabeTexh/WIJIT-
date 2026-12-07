# Implementation Plan: Reminder scheduler (soft nudges)

**Branch**: `feat/002-reminder-scheduler` | **Date**: 2026-12-08 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/002-reminder-scheduler/spec.md`

## Summary

One pure-Dart class in `lib/domain/reminder_scheduler.dart` with one question: given a `Reminder`, its
latest `ReminderInstance` (or none), the time now and the bedtime time of day (or none), is it *not
due*, *due at T*, or *missed at T*? No repository calls: the caller passes the data in, so every test
is a plain function call.

## Technical Context

**Language/Version**: Dart 3.12 (plain Dart only in `lib/domain/`)

**Primary Dependencies**: none new. Reuses Dev 3's `Reminder`, `ReminderInstance`, `ReminderKind`,
`ReminderPriority`, `ReminderScheduleType`, `ReminderInstanceStatus` (`lib/data/models/reminder.dart`).

**Storage**: N/A (the caller stores instances through `ReminderRepository`)

**Testing**: `flutter test test/domain/reminder_scheduler_test.dart`

**Target Platform**: Android app; runs on the plain Dart VM in tests

**Project Type**: mobile-app; this feature is a pure library inside it

**Performance Goals**: trivial (a few date calculations per reminder per check)

**Constraints**: no Flutter or platform imports; no `DateTime.now()`; local times only (the phone's
time zone, like the rest of the app)

**Scale/Scope**: 1 source file, 1 test file

## Constitution Check

| Rule | Status |
|---|---|
| I. Test-first | Pass: every task in `tasks.md` names its failing test first |
| II. Pure domain core | Pass: pure Dart; time passed in by the caller (from its `Clock`) |
| III. Thin native bridge | Pass: no native code |
| IV. Local and private | Pass: no data leaves the function |
| V. Non-intrusive | Pass: pause after bedtime (D21); no catch-up of stale nudges (D22) |
| VI. Progressive permissions | N/A |
| VII. Simplicity and reuse | Pass: no new dependency; Dev 3's models reused; hard reminders left to the existing native path |
| VIII. Course requirements | N/A: no UI |

## Project Structure

```text
specs/002-reminder-scheduler/
├── spec.md · plan.md · research.md · data-model.md · quickstart.md · tasks.md
├── contracts/scheduler-api.md
└── checklists/requirements.md

lib/domain/reminder_scheduler.dart
test/domain/reminder_scheduler_test.dart
```

**Structure Decision**: one file, like the suppression policy: the scheduler is a pure decision with
no state.

## Complexity Tracking

None.
