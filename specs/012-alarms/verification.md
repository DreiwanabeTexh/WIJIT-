# Verification: Alarms (spec 012)

Date: 2026-11-22. Devices: physical phone (Android 15; alarm volume set to 3 for the test and restored to 15) and the Pixel 8 emulator (Android 17). Debug build with `tool/alarm_debug.dart`; the reboot cases drove the stored alarms and the background flag directly through `run-as`.

## Automated
`flutter test` 117 pass (alarm request/event, fake scheduler, channel client, purity), `./gradlew test` 22 Kotlin tests pass (7 new: codec round trip with commas, quotes and emoji, malformed lines, the store, boot-plan boundaries, timing constants), `dart analyze` clean. The Kotlin tests caught a real bug (decoder fields in the wrong order) before it reached a device.

## Found on a real device
Scheduling failed with `SecurityException: needs SCHEDULE_EXACT_ALARM or USE_EXACT_ALARM`: on Android 12+ even `setAlarmClock` needs one of them. Fixed by declaring `USE_EXACT_ALARM` (auto-granted on Android 13+) and `SCHEDULE_EXACT_ALARM` (up to Android 12L). Arming now happens before storing, so a refused alarm is never saved. The spec was corrected.

## Device results
| Spec item | Where | Result |
|---|---|---|
| Rings on time, app closed, screen off (US1.1, SC-001) | phone | rang 0.8 s before the due time; foreground service (media-playback type) with the alarm notification, alarm-usage player running, screen woke |
| Full-screen alarm over the lock screen (FR-002) | emulator with a PIN | alarm screen shown over the keyguard with title, message, Stop and Snooze (screenshot); rang 2.1 s before due |
| Phone without a lock screen | phone | no full-screen screen; Android showed the notification with Stop/Snooze instead (the designed fallback) |
| Stop (US1.2) | emulator | service ended, alarm player no longer active, stored alarm cleaned |
| Snooze (US1.3, FR-004) | emulator | ringing stopped; stored alarm moved exactly 5 min later and re-armed with Android |
| Do Not Disturb (US1.4) | emulator, priority-only DND | alarm still rang: player started, `mutedState:none`, policy allows the alarm category. **Limit:** DND suppresses the full-screen screen (only sound and the notification) |
| Auto-stop (US1.5, FR-003) | emulator | an untouched alarm stopped itself 121 s after it began |
| Reboot: re-arm and missed rules (US2, FR-006, SC-003) | emulator | future alarm re-armed; 10-minute-old medication alarm rang at once; 2-hour-old one dropped |
| Background mode after reboot (US4, FR-011) | emulator | restarted when its flag was on; not started when off |
| Dart receives events (US3.3) | emulator | `rang` 20.1 s after scheduling, `stopped` after Stop |
| Schedule, cancel, list, replace, past time | unit tests on the fake and the channel client | pass |

Note: the boot broadcast reached the app about 30 s after the emulator reported boot complete (slow emulator); a real phone may also deliver it a little after boot.

## Not verified (honest list)
- **Audible output and vibration:** adb cannot hear or feel; only that the alarm-usage player started unmuted and the vibrator was started.
- **Android 12/12L path** (`SCHEDULE_EXACT_ALARM`) and the permission being revoked; **other phone makers** that kill background work or restrict boot receivers.
- **Time-zone and clock changes** (alarms are absolute times; the app should re-send them when it opens).
- **Force-stopped app:** Android cancels its alarms and sends no boot broadcast until the app is opened again (by design; the app re-sends alarms when opened).
- **A real reboot of the physical phone** (only the emulator was rebooted) and long unattended waits (hours).
- **Repeating alarms:** one-shot only; repeat logic belongs to Dev 2 and Dev 3.
- The "default alarm sound missing" fallback path.
