# Verification: Background Service (spec 011)

Date: 2026-11-21. Device: physical phone (TECNO CL8, Android 15). Debug build with `tool/background_debug.dart` for the app-closed proof (it can schedule a test nudge); release build of the real app for the switch, permission and memory checks. Taps, recents swipes and screenshots driven with `adb`.

## Automated
| Check | Result |
|---|---|
| `flutter test` (74 tests: contract incl. background and notification permission, `DemoNudger` x5, switch x4, onboarding with a third permission, plus earlier specs) | pass |
| `dart analyze` | no issues |
| `./gradlew :app:testDebugUnitTest` (15 Kotlin tests) | pass |

## On the phone
| Spec item | How checked | Result |
|---|---|---|
| Service runs in the foreground (FR-002) | start, then `dumpsys activity services` | `isForeground=true`, type `specialUse`, ongoing + foreground-service notification flags |
| Background Dart is alive (FR-003) | log from the headless engine | `BG_READY` logged |
| Bubble appears with the app closed (US1.1, SC-001) | start with a 20 s nudge, swiped the app out of recents, opened Settings | app screen gone (0 activity records), process and service still alive; bubble "OJO is still watching, even with the app closed." shown bottom-right over Settings; log `BG_NUDGE_SHOWN` 20.3 s after start, then retracted after 10 s |
| Start twice = one service (FR-004, SC-003) | started again while running | exactly 1 service instance |
| Stop (US2, FR-005, SC-002) | Stop from the debug screen | 0 service instances, no foreground notification, `isBackgroundRunning` false; stopping again did not crash |
| One shared bubble owner (FR-006) | "Show OJO" from the app screen with background mode off (regression of spec 005) | bubble shown bottom-left over Settings |
| Real app switch (FR-001, US1.3) | release app: turned the switch on, then off | service started and stopped with it; after reopening the app the switch showed ON while the service ran |
| Opt-in (FR-008) | fresh install | switch off, no service |
| Notification hidden without permission (gap found) | notifications denied, mode on | service runs, but Android posts 0 notifications for WIJIT |
| Notification permission in the flow (added) | third permission "Notifications": explanation, Continue opened `AppNotificationSettings`, granted, returned | tile showed Granted; with it granted the keep-watch notification is posted; after switching off no notification record remained (only the channel entry) |
| Idle memory, release | `dumpsys meminfo` PSS | app open, mode off 155.7 MB; app open, mode on 164.8 MB (+9 MB for the second engine); background (app screen not in front), mode on, idle: 81.8 MB total process |

## Found and fixed during this spec
- The keep-watch notification was invisible on Android 13+ without the notifications permission. Added "Notifications" as a third permission in the progressive flow (explanation first, then the app's notification settings, re-check on return), with new methods `hasNotificationPermission` / `requestNotificationPermission` on the contract.

## Not verified / limits (honest list)
- **Idle memory with the app screen truly destroyed:** in the release run `dumpsys meminfo` still reported one Activity after my recents swipe, so the 81.8 MB figure is "app in the background, service on", not proof of a destroyed screen. The app-closed behaviour itself was proven in the debug run (0 activity records, bubble shown).
- **I did not look at the notification shade**; I checked the notification through `dumpsys` instead.
- **Reboot, force-stop and battery-optimiser kills:** background mode does not start at boot and is stopped by Android's force-stop; some manufacturers kill background services aggressively. Not tested.
- **Notifications permission** was granted with `pm grant`, not by tapping the system toggle.
- **A real reminder from the background** is not wired yet; only the development test nudge runs there. Dev 2's scheduler plugs into `backgroundMain`.
- One phone, one to three trials per check.

## Addendum 2026-11-21: survival under battery restrictions (emulator, Android 17)
Debug build of the background debug tool on the Pixel 8 emulator; battery unplugged via `dumpsys battery unplug`, restored afterwards.
| Condition | Result |
|---|---|
| Forced deep Doze (`dumpsys deviceidle force-idle deep`), screen off | nudge scheduled for +20 s was shown at +20.4 s and retracted 10 s later; service stayed foreground |
| Battery saver on, app in the `restricted` standby bucket, screen off | same: shown at +20.4 s, retracted on time, service alive |

So the foreground service and its Dart timer keep running through Doze, battery saver and the restricted bucket on the emulator. **Still untested:** real phones from manufacturers with aggressive background killers, long idle periods (hours), and reboots. Exact alarms for hard reminders (Dev 3's research item) are a separate question.
