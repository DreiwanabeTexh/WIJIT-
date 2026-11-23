# Research: Spec 008 Feature Logic & Exact-Alarm Sync

**Date**: 2026-11-23 | **Branch**: `feat/008-features-logic` | **Owner**: Dev 3

## 1. Non-Colliding Native Alarm ID Scheme for Spec 012 `AlarmScheduler`

### Context
Dev 1's `AlarmScheduler` (`lib/platform/alarm_scheduler.dart`) identifies pending Android alarms by a single `int id` (scheduling the same `id` replaces the previous alarm). Both WIJIT Alarms (`reminders` table, `kind = alarm`) and Medications (`meds` table, potentially multiple doses per day) share this native scheduler.

### Decision
Reserve disjoint deterministic integer ranges:
- **Alarms (`ReminderKind.alarm`):** `alarmBaseId (100000) + reminder.id` (supports up to 99,999 alarms).
- **Medication doses (`Medication`):** `medBaseId (200000) + medication.id * 100 + doseIndex` (supports up to 100 daily doses per medication and millions of medications with zero overlap).

### Rationale
- Pure deterministic mapping requires zero extra database mapping table or migration (Constitution VII).
- `AlarmFeature.handleAlarmEvent(event)` and `MedFeature.handleAlarmEvent(event)` can immediately tell whether an incoming `AlarmEvent.id` belongs to them by range check and decode the exact entity ID without ambiguity.
- When a medication's dose count shrinks on edit (e.g., from 3 daily doses to 1), `MedFeature` cancels unused old dose slot IDs cleanly.

## 2. Medication "What Is Due" Dose-Window Semantics

### Decision
For each enabled `Medication` and each `minutesOfDay` in `scheduleMinutesOfDay`:
- Compute `scheduledFor = mostRecentDailyOrWeeklyOccurrence(timeOfDayMinutes: m, repeatDays: med.repeatDays, atOrBefore: now)`.
- The dose is due if `now.difference(scheduledFor) <= window` (default 60 minutes) **and** `(med.lastTakenAt == null || med.lastTakenAt!.isBefore(scheduledFor))`.

### Rationale
- Handles midnight rollover cleanly (e.g., 23:45 dose checked at 00:15).
- Prevents nag loops after the user marks a dose taken while still alerting subsequent doses later the same day.

## 3. Backwards-Compatible View-Model Upgrade

### Decision
Add an optional `{AlarmScheduler? alarmScheduler}` parameter to `RepositoryAlarmViewModel` and `RepositoryMedsViewModel`. When omitted (such as in existing Checkpoint 1/3 tests or fake view-models), they behave identically to Checkpoint 3; when provided (real app wiring), every create/edit/toggle/delete automatically syncs native exact alarms via `AlarmFeature` / `MedFeature`.
