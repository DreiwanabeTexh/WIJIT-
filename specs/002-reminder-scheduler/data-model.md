# Data model: spec 002 (in memory only)

## Inputs (Dev 3's models, unchanged)
| Field | Use |
|---|---|
| `Reminder.priority` | only `soft` is scheduled here (FR-002) |
| `Reminder.enabled` | disabled → never due |
| `Reminder.kind` | `screenTime` → never due (D6); `bedtime` → 2 h expiry, not paused |
| `Reminder.scheduleType` + `intervalMinutes` / `timeOfDayMinutes` / `repeatDays` / `scheduledAt` | when it is due |
| `Reminder.createdAt` | interval anchor when there is no instance |
| `ReminderInstance.status` | pending / shown / snoozed = open; others = handled |
| `ReminderInstance.scheduledFor` | last occurrence for timed schedules |
| `ReminderInstance.actedAt ?? updatedAt` | handled time for intervals (R2) |
| `bedtimeMinutes` (int?, 0..1439) | start of the pause window; null = no pause |

## Output: `ScheduleDecision`
| Variant | Meaning | Caller does |
|---|---|---|
| `NotDue` | nothing to do now | nothing |
| `Due(scheduledFor)` | show (or hold) a nudge now | create a pending instance, ask the policy, run the state machine |
| `Missed(scheduledFor)` | too old to show (D22) | create a dismissed instance (re-anchors intervals) |

## Expiry (D7, D22)
| Reminder | Expires at |
|---|---|
| interval (water, stretch, custom) | due + interval |
| bedtime, timed custom (daily, weekly, one-off) | due + 2 h |
