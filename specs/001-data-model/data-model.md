# Data Model: WIJIT Local Storage (Spec 001)

All model types live in `lib/data/models/` as immutable pure-Dart value objects (no `package:flutter` or `dart:ui` imports). Every model implements value equality (`==`, `hashCode`), `copyWith`, and `toString`.

Planned drift tables (Checkpoint 2) map 1:1 to the 9 tables in `docs/ARCHITECTURE.md`:
`reminders`, `reminder_instances`, `deferred_queue`, `notes`, `timers`, `meds`, `events`, `quiet_apps`, `settings`.

---

## 1. `Reminder` (`reminders`)

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `int` | `> 0`, unique primary key | Assigned by repository on `create` |
| `title` | `String` | trimmed, non-empty | Display title (e.g. `"Drink water"`, `"Morning alarm"`) |
| `message` | `String` | default `''` | Optional short OJO prompt |
| `kind` | `ReminderKind` | enum: `water`, `stretch`, `bedtime`, `screenTime`, `alarm`, `med`, `event`, `timer`, `custom` | Categorises soft wellness vs hard feature reminders |
| `priority` | `ReminderPriority` | enum: `soft`, `hard` | Soft suppressed while busy; hard bypasses game gate |
| `scheduleType` | `ReminderScheduleType` | enum: `interval`, `dailyTime`, `weeklyDays`, `oneOff` | Determines which schedule fields apply |
| `intervalMinutes` | `int?` | required & `> 0` when `scheduleType == interval` | Recurring interval in minutes |
| `timeOfDayMinutes` | `int?` | required & `0..1439` when `dailyTime` or `weeklyDays` | Minutes since midnight (`hour * 60 + minute`) |
| `repeatDays` | `Set<int>` | subset of `1..7` (ISO Mon..Sun); non-empty when `weeklyDays` | Stored as comma-separated ints in drift |
| `scheduledAt` | `DateTime?` | required when `scheduleType == oneOff` | Target timestamp for one-off reminders |
| `enabled` | `bool` | default `true` | Disabled reminders are skipped by scheduler |
| `sourceType` | `String?` | optional (`'med'`, `'event'`, `'timer'`, etc.) | Optional link to feature table |
| `sourceId` | `int?` | optional `> 0` | Optional FK to feature record |
| `createdAt` | `DateTime` | required | Supplied from caller `Clock` |
| `updatedAt` | `DateTime` | required | Supplied from caller `Clock` |

## 2. `ReminderInstance` (`reminder_instances`)

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `int` | `> 0`, unique primary key | Assigned on `createInstance` |
| `reminderId` | `int` | FK → `reminders.id` (`ON DELETE CASCADE`) | Parent reminder rule |
| `scheduledFor` | `DateTime` | required | Planned trigger timestamp |
| `status` | `ReminderInstanceStatus` | enum: `pending`, `shown`, `acted`, `snoozed`, `retracted`, `suppressed`, `dismissed` | Lifecycle state |
| `snoozedUntil` | `DateTime?` | required when `status == snoozed` | Next due time after snooze |
| `actedAt` | `DateTime?` | optional | Set when user taps action (`acted`) |
| `updatedAt` | `DateTime` | required | Last state transition timestamp |

**Due rule (`getDueInstances(now)`):**
- `status == pending` and `!scheduledFor.isAfter(now)`, OR
- `status == snoozed` and `snoozedUntil != null && !snoozedUntil.isAfter(now)`.
- Ordered ascending by effective due time (`snoozedUntil ?? scheduledFor`), then `id`.

## 3. `DeferredNudge` (`deferred_queue`)

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `int` | `> 0`, unique primary key | Assigned on `enqueue` |
| `reminderId` | `int` | `> 0` | Source reminder ID |
| `instanceId` | `int?` | optional `> 0` | Optional source instance ID |
| `title` | `String` | trimmed, non-empty | Short label for Sanctuary hub |
| `message` | `String` | default `''` | Nudge copy |
| `reason` | `SuppressionReason` | enum: `game`, `fullscreenVideo`, `call`, `dnd`, `quietApp` | Coarse category ONLY — **never** stores `foregroundPackage` (Constitution IV) |
| `status` | `DeferredNudgeStatus` | enum: `queued`, `resurfaced`, `dismissed` | Starts as `queued` |
| `queuedAt` | `DateTime` | required | Used for FIFO ordering |
| `expiresAt` | `DateTime?` | optional; if set, must be after `queuedAt` | Stale soft nudges ignored when `!expiresAt.isAfter(now)` |
| `resurfacedAt` | `DateTime?` | set on `markResurfaced` | Timestamp when shown after busy session |

**Pending rule (`getPending({now})`):**
- `status == queued` and (if `now != null` and `expiresAt != null`: `expiresAt.isAfter(now)`).
- Ordered FIFO ascending by `queuedAt`, then `id`.

## 4. `QuietApp` (`quiet_apps`)

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `packageName` | `String` | trimmed, non-empty, primary key | User-selected Android package (e.g. `com.mobile.legends`) |
| `displayName` | `String` | trimmed, non-empty | Human-readable label shown in Sanctuary hub |
| `addedAt` | `DateTime` | required | When the user added it |

Ordered ascending by `displayName` (case-insensitive), then `packageName`.

## 5. `AppSettings` (`settings`)

Backed by a key-value `settings` table (`key TEXT PRIMARY KEY`, `value TEXT NOT NULL`) in drift, exposed as a single typed value object:

| Field | Type | Constraints | Default |
|---|---|---|---|
| `overlayCorner` | `OverlayCorner` | `bottomLeft` or `bottomRight` (from `lib/platform/overlay_request.dart`) | `OverlayCorner.bottomRight` |
| `retractSeconds` | `int` | `8 <= value <= 12` (Constitution V; constructor validates) | `10` |
| `defaultSnoozeMinutes` | `int` | `> 0` | `10` |

Consumers: `overlayCorner` and `retractSeconds` feed Dev 2's `OverlayRequest`; `defaultSnoozeMinutes` feeds the soft-nudge "In a bit" action.

**Schema v3** removed `hardRemindersBypassDnd` (hard reminders always bypass DND, D9, natively) and `backgroundModeEnabled` (the real switch is native, `ContextGate.startBackground()` / `stopBackground()` / `isBackgroundRunning()`). The v2 → v3 migration deletes the `hard_reminders_bypass_dnd` and `background_mode_enabled` keys from `settings`; the other keys and all other tables are untouched.

## 6. `Note` (`notes`)

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `int` | `> 0`, primary key | Assigned on `create` |
| `title` | `String` | trimmed, non-empty | Note heading |
| `content` | `String` | default `''` | Body text |
| `isPinned` | `bool` | default `false` | Pinned notes sort first |
| `createdAt` | `DateTime` | required | Creation time |
| `updatedAt` | `DateTime` | required | Last edit time |

Ordered by `isPinned` descending, then `updatedAt` descending, then `id` descending.

## 7. `TimerEntry` (`timers`)

Named `TimerEntry` to avoid colliding with `dart:async`'s `Timer`.

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `int` | `> 0`, primary key | Assigned on `create` |
| `label` | `String` | trimmed, non-empty | Display name (e.g. `"Study sprint"`) |
| `durationSeconds` | `int` | `> 0` | Configured total length |
| `remainingSeconds` | `int` | `0 <= value <= durationSeconds` | Remaining time when idle/paused |
| `status` | `TimerStatus` | enum: `idle`, `running`, `paused`, `completed` | Lifecycle state |
| `startedAt` | `DateTime?` | optional | When last started |
| `endsAt` | `DateTime?` | required when `status == running` | Target completion time (survives restarts) |
| `createdAt` | `DateTime` | required | Creation time |
| `updatedAt` | `DateTime` | required | Last state change |

**Due rule (`getDue(now)`):** `status == running && endsAt != null && !endsAt.isAfter(now)`, ordered ascending by `endsAt`, then `id`.

## 8. `Medication` (`meds`)

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `int` | `> 0`, primary key | Assigned on `create` |
| `name` | `String` | trimmed, non-empty | Medication name |
| `dosage` | `String` | trimmed, non-empty | e.g. `"500 mg"`, `"1 tablet"` |
| `notes` | `String` | default `''` | Instructions (e.g. `"After breakfast"`) |
| `scheduleMinutesOfDay` | `List<int>` | non-empty, each `0..1439`, sorted unique | One or more daily dose times |
| `repeatDays` | `Set<int>` | subset of `1..7`; empty means every day | ISO Mon..Sun |
| `enabled` | `bool` | default `true` | Active toggle |
| `lastTakenAt` | `DateTime?` | optional | Updated via `markTaken(id, takenAt)` |
| `createdAt` | `DateTime` | required | Creation time |
| `updatedAt` | `DateTime` | required | Last edit time |

Ordered ascending by earliest `scheduleMinutesOfDay.first`, then `name` (case-insensitive), then `id`.

## 9. `ScheduleEvent` (`events`)

| Field | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `int` | `> 0`, primary key | Assigned on `create` |
| `title` | `String` | trimmed, non-empty | Event or birthday title |
| `description` | `String` | default `''` | Optional details |
| `eventDate` | `DateTime` | required | Target date (and time when `!isAllDay`) |
| `isBirthday` | `bool` | default `false` | Birthday flag |
| `isAllDay` | `bool` | default `false` | All-day flag (birthdays default to `true`) |
| `recurYearly` | `bool` | default `isBirthday` | Repeats each year on same month/day (Feb 29 → Feb 28 in non-leap years) |
| `remindBeforeMinutes` | `int` | `>= 0` | Lead time before occurrence when reminder triggers |
| `enabled` | `bool` | default `true` | Active toggle |
| `createdAt` | `DateTime` | required | Creation time |
| `updatedAt` | `DateTime` | required | Last edit time |

**Recurrence & query rules:**
- `nextOccurrenceOnOrAfter(DateTime from)`:
  - Non-recurring (`!recurYearly`): returns `eventDate` if `!eventDate.isBefore(from)`, else `null`.
  - Yearly (`recurYearly`): builds the occurrence in `from.year` (clamping Feb 29 → Feb 28 in non-leap years, preserving hour/minute/second of `eventDate`); if that occurrence is before `from`, advances to `from.year + 1`.
- `getUpcoming(from, to)`: enabled events whose `nextOccurrenceOnOrAfter(from)` is non-null and `!occ.isAfter(to)`, ordered ascending by occurrence then `id`.
- `getDue(now)`: enabled events where an occurrence `occ` exists with trigger time `trigger = occ.subtract(Duration(minutes: remindBeforeMinutes))` satisfying `!trigger.isAfter(now) && !occ.isBefore(now)` (i.e. inside the active lead window up to the event time), ordered ascending by `occ` then `id`.
