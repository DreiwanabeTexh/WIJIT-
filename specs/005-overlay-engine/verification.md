# Verification: Corner Overlay Engine (spec 005)

Date: 2026-11-21. Device: physical phone (TECNO CL8, Android 15). Dev screen: `tool/overlay_debug.dart` (buttons: show bottom-left, show bottom-right, hide). Taps and screenshots driven with `adb`; Settings used as "another app".

## Automated
| Check | Result |
|---|---|
| `flutter test` (35 tests: overlay event stream on fake and channel client, placeholder bubble incl. graded hierarchy, purity) | pass |
| `dart analyze` | no issues |
| `./gradlew :app:testDebugUnitTest` (15 Kotlin tests: `OverlayLifecycleTest` x8 timing rules with a fake clock, `GameDetectorTest` x7) | pass |

## On the phone
| Spec item | How checked | Result |
|---|---|---|
| Bottom-left bubble over another app (US1.1, SC-001) | show bottom-left, switch to Settings, screenshot | translucent bubble bottom-left over Settings |
| Bottom-right bubble (US1.2) | show bottom-right, switch to Settings, screenshot | bubble bottom-right |
| Never takes focus (US1.4, FR-002) | `dumpsys window` while the bubble was up | Settings stayed the focused window |
| Retract on its own (US1.3, SC-002) | untouched bubble | `retracted` arrived 10.06 s after the show (log timestamps) |
| Tap the action (US2.1, SC-003) | real tap on the bubble's button with `adb input tap` | bubble gone within the 1 s screenshot; app log `OVERLAY_EVENT actionTapped`, exactly one event |
| Retracted event (US2.2) | untouched bubble | `OVERLAY_EVENT retracted`, one event |
| Hide on request sends no event (US2.3, FR-007) | show, hide after 2 s, waited 13 s | no event |
| Replace (US3.1, FR-008) | show, show again 4 s later | one `retracted` event 10.05 s after the second show, none for the first |
| No permission, no bubble (US4, SC-005) | `appops ... SYSTEM_ALERT_WINDOW deny`, then show | nothing on screen; app log `OVERLAY_SHOW refused no_overlay_permission`; no crash |
| Memory returns (US3.2, SC-004), release build, 2 runs | `dumpsys meminfo` PSS, app in background | baseline 78.5 / 78.2 MB; bubble showing 116.4 / 116.3 MB (+38 MB); after it left 83.6 / 78.9 MB (+5 / +0.7 MB) |

## Notes
- One earlier run of the bottom-right test logged no Dart lines even though the bubble appeared and disappeared correctly on screen; a rerun logged both `OVERLAY_SHOW ok bottomRight` and `OVERLAY_EVENT actionTapped`. Treated as a log capture glitch, not a code fault.
- First-frame time was not re-measured here; ADR-0001 measured 182 ms in release (same mechanism).

## Not verified / out of scope (honest list)
- **App fully closed:** the bubble is triggered from running Dart code. Showing it when the app has been swiped away needs a foreground service hosting Dart code (own permission and notification). Not built, not tested; recommended as its own spec before Milestone 2 scheduling.
- **Retract with the app's screen closed while a bubble is up:** not tested.
- **Rotation, small screens, other phones and Android versions:** one phone only.
- **10-of-10 trial counts:** each check ran 1 to 3 times, not 10.
- The bubble is a placeholder; the final speech bubble and art come from Assets 2.

## Addendum 2026-11-21: automated end-to-end test
`patrol_test/overlay_test.dart` (Pixel 8 emulator, Android 17): on a fresh install the app shows "Not granted"; the test grants "Display over other apps" through the app's own explanation and Android's settings screen with native automation, returns to the app, taps Show OJO, and asserts the app reports "Last bubble: it left on its own" between 8.0 and 12.0 seconds later. Passed (52 s). This covers retract timing, the permission flow and the event reaching the app on a second Android version.
