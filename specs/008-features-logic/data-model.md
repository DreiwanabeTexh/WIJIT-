# Data Model: Feature Logic Types (Spec 008)

Reuses all 9 entities from Spec 001 (`specs/001-data-model/data-model.md`) and adds two lightweight pure-Dart read models in `lib/data/features/`:

## `DueMedicationDose`
| Field | Type | Constraints | Notes |
|---|---|---|---|
| `medication` | `Medication` | required | Parent enabled medication |
| `doseIndex` | `int` | `>= 0` | Index into `medication.scheduleMinutesOfDay` |
| `scheduledFor` | `DateTime` | required | Exact scheduled timestamp of the due dose (`<= now`) |

## `DueItemsSnapshot`
| Field | Type | Notes |
|---|---|---|
| `checkedAt` | `DateTime` | Timestamp from injected `Clock` |
| `dueAlarms` | `List<Reminder>` | Enabled due alarms (unmodifiable) |
| `dueTimers` | `List<TimerEntry>` | Running timers with `endsAt <= checkedAt` (unmodifiable) |
| `dueMedDoses` | `List<DueMedicationDose>` | Enabled untaken due medication doses (unmodifiable) |
| `dueEvents` | `List<ScheduleEvent>` | Enabled events/birthdays inside lead window (unmodifiable) |
| `isEmpty` / `totalCount` | derived getters | Convenience checks for scheduler / background loop |
