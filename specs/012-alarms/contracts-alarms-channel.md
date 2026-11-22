# Contract: alarms (channel `com.wijit/alarms`, Dart `AlarmScheduler`)

For Dev 2 and Dev 3: use the pure-Dart `AlarmScheduler` (`lib/platform/alarm_scheduler.dart`) and test against `FakeAlarmScheduler(clock)`. Kotlin only rings and reports; **you decide which alarms exist**.

| Dart | Channel method | Notes |
|---|---|---|
| `schedule(AlarmRequest)` | `schedule` {id, atMillis, title, message, kind} | same id replaces; throws `AlarmRefused('time_in_past')` for a past time; other reasons: `exact_alarm_not_allowed` (Android 12/12L only), `schedule_failed`, `not_available` |
| `cancel(id)` | `cancel` {id} | unknown id is harmless |
| `pending()` | `pending` -> list of maps | soonest first; empty on failure |
| `events` | native -> Dart `alarmEvent` {id, type} | type `rang`, `stopped`, `snoozed`; only while the app or the background service is running |

Behaviour you can rely on: alarms ring on time with the app closed and the screen off (kind `alarm` or `medication`); Stop silences; Snooze re-arms the same alarm 5 minutes later; untouched alarms stop after 2 minutes; after a reboot future alarms are re-armed, ones missed by up to 30 minutes ring at once, older ones are dropped.

**One-shot only:** to repeat, schedule the next occurrence when you see `rang` and when the app opens. Do not use this path for soft nudges (those stay the OJO bubble).
