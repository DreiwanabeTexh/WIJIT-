# Feature Specification: Feature Logic — Notes, Alarm, Timer, Meds, and Events (Birthdays)

**Feature Branch**: `feat/008-features-logic`

**Created**: 2026-11-23

**Status**: Draft

**Input**: User description: "Spec 008 (logic): notes, alarm, timer, meds and events including birthdays: create, edit, delete and what is due. Use feature number 008 and short name features-logic. Depends on 001 and 002. Assets 1 builds the screens."

## User Scenarios & Testing *(mandatory)*

This specification covers the pure-Dart business logic for WIJIT's five built-in utility features — **notes, alarms, timers, medications, and events (including yearly birthdays)** — built directly on Spec 001's local repositories and integrating optionally with Spec 012's exact-alarm contract. Assets 1 builds the UI screens; Dev 3 owns this logic and its view-model integration.

### User Story 1 - Manage Notes locally (Priority: P1)

Users can create, edit, pin/unpin, search, and delete personal notes stored locally on the device.

**Why this priority**: Core utility listed in the PRD Sanctuary hub.

**Independent Test**: Automated unit tests exercise create, edit, pin toggle, keyword search, and delete against local storage with zero device needed.

**Acceptance Scenarios**:

1. **Given** an empty notes store, **When** a user creates, edits, pins, searches, and deletes notes, **Then** pinned notes always sort first followed by most recently updated, and search matches title or content case-insensitively.

---

### User Story 2 - Manage Hard Alarms and know what is due (Priority: P1)

Users can create, edit, enable/disable, and delete daily or weekday-repeating alarms, determine which alarms are due at any given timestamp, and keep repeating alarms synchronized with Android's one-shot exact-alarm scheduler (Spec 012).

**Why this priority**: Alarms are hard schedule reminders that must fire reliably on time even with the app closed.

**Independent Test**: Using an injected fake clock and fake exact-alarm scheduler, verify create/edit/toggle/delete, next-occurrence calculation, "what is due" within the grace window, automatic re-arming when an alarm rings, and full reconciliation on app startup.

**Acceptance Scenarios**:

1. **Given** an enabled weekday alarm at 06:30, **When** the clock reaches 06:30 on a weekday, **Then** the alarm is reported as due; on a weekend or when disabled, it is not due.
2. **Given** an alarm is created or enabled while an exact-alarm scheduler is attached, **When** it is saved, **Then** its next strictly future occurrence is scheduled; when disabled or deleted, its native alarm is cancelled.
3. **Given** a repeating alarm fires (`rang` event), **When** the alarm logic handles the event, **Then** the next future occurrence is automatically scheduled.

---

### User Story 3 - Manage Countdown Timers and detect completion (Priority: P1)

Users can create, edit, start, pause, resume, reset, delete, and check due countdown timers using an injected clock so running timers survive app restarts via their persisted target end time.

**Why this priority**: Built-in timers are part of the Sanctuary feature checklist and must stay accurate across pauses and restarts.

**Independent Test**: With a fake clock, start a timer, advance time, pause (checking remaining seconds), resume, advance past end time, verify it appears in "what is due", and verify completing due timers transitions them to `completed`.

**Acceptance Scenarios**:

1. **Given** a running 5-minute timer started at 10:00, **When** checked at 10:04, **Then** remaining seconds is 60 and it is not due; at 10:05, remaining seconds is 0 and it is reported as due.
2. **Given** a due running timer, **When** due timers are completed, **Then** its status becomes `completed`, remaining seconds becomes 0, and subsequent due checks return empty.

---

### User Story 4 - Manage Medications, dose windows, and exact-alarm sync (Priority: P1)

Users can create, edit, enable/disable, mark doses taken, delete medications (supporting multiple daily dose times and optional weekday schedules), determine which specific doses are currently due without re-alerting doses already taken, and sync every enabled dose to the exact-alarm scheduler (Spec 012).

**Why this priority**: Medication adherence is a primary SDG 3 goal in WIJIT's PRD.

**Independent Test**: With a fake clock and fake exact-alarm scheduler, verify multi-dose medications report the right dose as due, stop reporting that dose once marked taken, still report the later dose on the same day, and schedule/cancel distinct native alarm IDs per dose without colliding with alarm IDs.

**Acceptance Scenarios**:

1. **Given** a daily medication scheduled at 08:00 and 20:00, **When** checked at 08:10 before being marked taken, **Then** the 08:00 dose is reported as due; after marking taken at 08:12, checking at 08:15 reports nothing due; at 20:05, the 20:00 dose is reported as due.
2. **Given** a medication is created with two daily doses while an exact-alarm scheduler is attached, **When** saved, **Then** two distinct medication-kind native alarms are scheduled; disabling or deleting cancels both.

---

### User Story 5 - Manage Events including Yearly Birthdays and aggregate all due items (Priority: P1)

Users can create, edit, delete, and query upcoming or due events and yearly birthdays (including Feb 29 leap-day handling), and callers (such as OJO's scheduler or background engine) can query a single unified "what is due right now" summary across alarms, timers, medications, and events.

**Why this priority**: Birthdays and events complete the PRD feature checklist, and the unified due summary makes Dev 2/Dev 1 integration trivial.

**Independent Test**: With a fake clock, verify one-off events, yearly birthdays (including Feb 29 in a non-leap year), lead-time `remindBeforeMinutes` due windows, and the unified `DueItemsSnapshot` across all four time-based features.

**Acceptance Scenarios**:

1. **Given** a birthday on Feb 29 with a 60-minute lead reminder at 09:00, **When** checked at 08:30 on Feb 28 in a non-leap year, **Then** the birthday is reported as due and appears in upcoming events.
2. **Given** a due alarm, a due timer, an untaken medication dose, and a due event at timestamp `now`, **When** the unified due checker runs, **Then** all four appear in one `DueItemsSnapshot`.

---

### Edge Cases

- **Time-of-day boundary / exact match:** Scheduling an exact alarm strictly requires `at > now` (Spec 012 FR-008 refuses `at <= now`), so `nextOccurrence` advances to the next valid day when the time of day equals or precedes `now`.
- **Midnight rollover:** An alarm or medication scheduled at 23:50 queried at 00:05 the next day still checks yesterday's occurrence inside the grace/due window.
- **Disabled items:** Disabled alarms, medications, and events are never returned by "what is due" and are cancelled from the native exact-alarm scheduler.
- **Collision-free native alarm IDs:** Alarm IDs (`100000 + reminderId`) and medication dose IDs (`200000 + medId * 100 + doseIndex`) never collide when both use `AlarmScheduler`.
- **Reconciliation after force-stop or timezone change:** Calling `reconcileAll()` re-arms every enabled alarm and medication dose and cancels orphaned pending native alarms.
- **Validation errors:** Empty titles/names/dosages, invalid minutes of day, or non-positive timer durations fail fast with `ArgumentError`.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Pure-Dart feature logic MUST cover create, edit, delete, and query operations for notes, alarms, timers, medications, and events (including birthdays).
- **FR-002**: Every time-dependent calculation MUST use an injected `Clock` with zero direct `DateTime.now()` calls.
- **FR-003**: Feature logic MUST compute "what is due" deterministically for alarms, timers, medication doses (respecting `lastTakenAt`), and events/birthdays (respecting `remindBeforeMinutes` and yearly Feb 29 recurrence), plus provide a unified `DueItemsSnapshot`.
- **FR-004**: Alarms and medications MUST optionally synchronize with Spec 012's `AlarmScheduler` using non-colliding IDs: scheduling next future occurrences on create/edit/enable, cancelling on disable/delete, re-arming repeating schedules on `AlarmEventType.rang`, and exposing `reconcileAll()` for startup/force-stop recovery.
- **FR-005**: All feature logic files under `lib/data/features/` MUST contain zero Flutter or `dart:ui` imports (Constitution II) and zero network/analytics access (Constitution IV).
- **FR-006**: Existing view-model contracts (`AlarmViewModel`, `MedsViewModel`) MUST remain backwards-compatible while optionally accepting an `AlarmScheduler` so UI mutations automatically keep native exact alarms in sync.

### Key Entities

- **DueMedicationDose**: Pairs a `Medication`, `doseIndex`, and the exact `DateTime scheduledFor` of the untaken due dose.
- **DueItemsSnapshot**: Point-in-time summary (`checkedAt`, `dueAlarms`, `dueTimers`, `dueMedDoses`, `dueEvents`) with `isEmpty` and `totalCount`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of create, edit, delete, and "what is due" behaviors across notes, alarms, timers, medications, and events (including birthdays) pass deterministic automated tests with `FakeClock` in under 5 seconds with no device required.
- **SC-002**: Exact-alarm synchronization (create, edit, toggle, delete, `rang` re-arm, multi-dose non-collision, and `reconcileAll`) passes 100% against `FakeAlarmScheduler` with zero `AlarmRefused('time_in_past')` failures.
- **SC-003**: 100% of `lib/data/features/` files pass `data_purity_test.dart` (zero Flutter imports) and `data_privacy_test.dart` (zero network/analytics imports).
- **SC-004**: `dart analyze` reports 0 issues and the entire `flutter test` suite passes with 0 failures.

## Assumptions

- Spec 002 (Dev 2's soft-vs-hard reminder scheduler) is not yet merged; Spec 008 logic exposes pure-Dart due queries and `DueItemsSnapshot` so Dev 2's scheduler can consume them cleanly whenever ready without circular dependencies.
- Default due windows (`15 min` grace for alarms, `60 min` dose window for medications) are configurable optional parameters so Dev 2 or Dev 1 can tune them during integration.
- Only alarms (`AlarmKind.alarm`) and medications (`AlarmKind.medication`) use Spec 012's loud `AlarmScheduler` path (per `docs/hard-reminders-android.md` and Constitution V); notes, timers, and events never use the loud alarm channel.
