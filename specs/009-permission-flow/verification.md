# Verification: Progressive Permission Flow (spec 009)

Date: 2026-11-21. Device: physical phone (TECNO CL8, Android 15). Build: release APK (`flutter build apk --release`), installed after `adb uninstall` so both permissions started off (fresh install). Taps and screenshots driven with `adb`; permissions granted in the system settings step with `adb shell appops` (the toggle itself was not tapped by hand).

## Automated
| Check | Result |
|---|---|
| `flutter test` (56 tests: view-model x11, screens x5, shell x6, plus earlier specs) | pass |
| `dart analyze` | no issues |
| `./gradlew :app:testDebugUnitTest` (15 Kotlin tests) | pass |

## On the phone
| Spec item | How checked | Result |
|---|---|---|
| Nothing requested on open (US1.1, SC-001) | fresh install, launch | both "Not granted"; WIJIT stayed the focused window, no settings screen opened |
| Explanation before any request (US1.2, FR-002) | tapped each permission | plain-language card with Not now and Continue; WIJIT still focused (nothing requested) |
| Not now (US1.4, FR-003) | tapped Not now | card closed, WIJIT still focused, nothing requested |
| Continue opens the right settings screen (US1.3) | Continue on each | overlay opened `OverlaySettingsActivity`; usage opened `UsageAccessSettingsActivity` |
| Grant then return (US2.1, SC-002) | granted in settings, returned to WIJIT | overlay and usage access both flipped to "Granted" automatically |
| Refuse then return (US2.2, SC-002) | left settings without granting, returned | still "Not granted", no crash |
| Missing overlay permission explained (US3.1, FR-006) | Show OJO before granting | message: OJO needs "Display over other apps"; no bubble, no crash |
| Show OJO with permission (end to end) | granted, Show OJO, switched to Settings | bubble bottom-left over Settings |
| Events reach the app UI | after the bubble left | "Last bubble: it left on its own" |

## Not verified / notes
- The system toggle was granted with `appops`, not tapped by hand; the real toggle may behave differently on other phones.
- Back from the overlay-settings page goes to Android's "App info" page first, not WIJIT; resume re-check still works when WIJIT comes back (observed).
- Revoking a permission while the app is away is covered by a unit test, not tested on the phone.
- Pressing Continue twice quickly is covered by a unit test only.
- Usage access: with it denied, game detection is off (spec 004 behaviour), but the app does not yet show a dedicated "game detection is off" banner beyond the "Not granted" label.
- One phone only; 1 trial per check.
- Shell and explanation screens are minimal on purpose; Assets 1 can restyle them (view-model and logic stay).
