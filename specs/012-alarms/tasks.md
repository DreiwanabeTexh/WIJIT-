# Tasks: Alarms (spec 012)

- [x] **T1 Dart contract.** Tests `alarm_request_test` (map round trip with epoch ms, equality, kinds), `fake_alarm_scheduler_test` (schedule/pending sorted by time, replace same id, cancel, past time refused, fire removes and emits rang, events stream), `method_channel_alarm_scheduler_test` (calls, pending parse, `time_in_past` -> AlarmRefused, native event parsing, unknown ignored), purity test additions. Code: the five `lib/platform/alarm_*` files.
- [x] **T2 Kotlin store + boot plan.** Test `AlarmStoreTest`: JSON round trip, replace by id, remove, `planAfterBoot` (future re-armed, missed <= 30 min fires now, older dropped, boundary), snooze time. Code `AlarmStore.kt`.
- [x] **T3 Native alarm path.** `AlarmScheduling` (setAlarmClock), `AlarmReceiver`, `AlarmRingService` (sound, vibration, notification, 2 min stop, Stop/Snooze), `AlarmActivity`, `AlarmChannelHandler` (schedule/cancel/pending + events), manifest. Proof: build + T5.
- [x] **T4 Boot.** `BootReceiver` (re-arm + background-mode flag) and `OjoService` persists the flag. Proof: T6.
- [x] **T5 Device proof (phone).** Alarm in ~1 min with the app closed and screen off rings and shows over the lock screen; Stop; Snooze (short); DND; 2-minute auto stop (or shortened check); cancel.
- [x] **T6 Reboot proof (emulator).** Future alarm re-armed and rings; 10-min-old rings at once; 2-h-old dropped; background mode restarted only if it was on.
- [x] **T7** analyze/tests green, verification.md, ROADMAP + contract notes, tell Dev 2/Dev 3.
