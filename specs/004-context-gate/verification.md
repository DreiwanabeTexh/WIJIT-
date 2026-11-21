# Verification: Context Gate (spec 004)

Date: 2026-11-21. Device: physical phone (TECNO CL8, Android 15), debug build, probe screen `tool/context_gate_probe.dart` printing a snapshot every 3 s. Permissions toggled from the PC with `adb shell appops`.

## Automated
| Check | Result |
|---|---|
| `flutter test` (Dart: snapshot, overlay request, fake, channel client with mocked channel, purity) | pass |
| `dart analyze` | no issues |
| `./gradlew :app:testDebugUnitTest` (Kotlin `GameDetectorTest`, 7 tests) | pass |

## On the phone
| Spec item | How checked | Result |
|---|---|---|
| Foreground app (US1.1/1.2, FR-001) | opened Settings, the launcher, Roblox, a fighting game | reported the right package each time |
| Game via curated list (FR-003) | Roblox in foreground | `isGameLikely: true` (5 of 5 prints) |
| Game via Android category (FR-003) | a non-listed fighting game in foreground | `isGameLikely: true` (3 of 3 prints) |
| Non-game app | Settings, launcher | `isGameLikely: false` |
| Do Not Disturb (US1.5) | `cmd notification set_dnd priority`, then `off` | `isDnd` true, then false |
| Usage access denied (SC-004, FR-002) | `appops set ... GET_USAGE_STATS deny` | `foregroundPackage` and `isGameLikely` null (unavailable), other facts still reported, no crash |
| Permission status (US3, FR-007) | toggled overlay permission with `appops` | `hasOverlayPermission` false then true; `hasUsageAccess` followed the setting |
| Works with no visible screen (FR-012) | probe kept running while other apps were in front | yes |
| Speed | 10-20 snapshots | 23-434 ms, typically about 150 ms (24 h event scan) |

## Found and fixed during verification
- The launcher reported `isGameLikely: null` because Android hides non-launchable apps from the category lookup. A hidden app cannot be a launchable game, so the handler now reports `false` for "package not found" (other failures stay null).

## Not verified (honest list)
- **In a call (US1.4):** no call was placed. The check (`AudioManager` call or communication mode) is implemented but unproven on the device.
- **Fullscreen landscape video without a game (US1.3):** not tested with a real video. The heuristic (landscape display and media audio playing) fired during a landscape game with sound, which is the known limit in `research.md` #6; it is harmless for suppression because a game is suppressed anyway, but may over-report. Re-check in the Milestone 2 suppression tests.
- **Mobile Legends and Clash of Clans:** installed on the phone but not opened; Roblox covered the curated-list path.
- **"Settings screens open" for `requestOverlayPermission` and `requestUsageAccess` (US3.2):** implemented; the screens were not exercised by hand.
- **Other devices and Android versions:** one phone only.
- **SC-002/SC-003 "10 of 10 trials":** the game and DND checks had 3-7 trials each, not 10; call and video were not run.

## Addendum 2026-11-21: second Android version (emulator) and the call check
- **Second environment:** the same probe ran on the Pixel 8 emulator (Android 17, API 37): foreground app, usage access and overlay permission were reported correctly, snapshot took 6-18 ms. So the gate also works on Android 17, not only on the physical Android 15 phone.
- **In a call still NOT verified.** The emulator's simulated call (`adb emu gsm call/accept`) did not register with Android at all (`dumpsys telephony.registry` showed `mCallState=0`, audio mode stayed `MODE_NORMAL`), so `isInCall` staying false there proves nothing. This needs a real call on a real phone while the probe runs (the probe now prints for 2 minutes).
- Fullscreen landscape video without a game is also still unverified (no video content available to the emulator or the test).

## Addendum 2026-11-21 (harness): in-call and fullscreen-video logic
No call minutes were available and the emulator cannot place a call, so the detection logic was verified with a **debug-only harness** (the app sets the audio mode / plays silent media itself; refused in release builds because they are not debuggable). Pixel 8 emulator, Android 17, scripted probe built with `--dart-define=PROBE_SCRIPT=true`.
| Check | Result |
|---|---|
| `isInCall` while audio mode = `MODE_IN_COMMUNICATION` (what Android sets for app-based calls) | true in 2 of 2 snapshots while the mode was held; false before it was set and after (Android released the mode about 2 s before the script's reset, so the third snapshot showed false) |
| `isInCall` in normal mode | false |
| `isFullscreenLandscapeVideo`: landscape + media playing | true (2 of 2) |
| landscape, no media | false (3 of 3) |
| portrait + media playing | false (2 of 2) |
| portrait, no media | false |
**What this proves:** my code reads the audio mode and the display rotation + media state correctly. **What it does not prove:** that a real phone call or a real video app sets exactly those states. Android's documentation says telephony calls use `MODE_IN_CALL` and app-based calls `MODE_IN_COMMUNICATION`, but no real call was placed. The "real call" check (and a real video) remain open for whenever a call is possible; a free option is a Zoom or Meet meeting joined alone, which uses the communication mode.
