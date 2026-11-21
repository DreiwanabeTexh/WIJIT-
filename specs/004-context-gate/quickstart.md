# Quickstart: validating the Context Gate

## Automated (no device)
```bash
flutter test test/platform      # contract, fake, channel client (mocked channel)
dart analyze
cd android && ./gradlew test    # Kotlin game-detection logic
```
Expected: all pass. This covers SC-001 and the unavailable-fact rule.

## On a phone (USB debugging on)
```bash
# install a debug build that runs the probe screen
flutter run -d <device-id> -t tool/context_gate_probe.dart

# usage access can be granted for testing without the settings screen:
adb shell appops set com.wijit.wijit GET_USAGE_STATS allow
```
The probe screen prints a snapshot every 3 seconds (5 times) to the console. During those prints, switch to another app, turn Do Not Disturb on, and so on.

| Check | How | Expected |
|---|---|---|
| Foreground app | open Settings during the prints | `foregroundPackage` is the Settings package |
| Usage access denied | `adb shell appops set com.wijit.wijit GET_USAGE_STATS deny` | `foregroundPackage` and `isGameLikely` are `null`, app does not crash |
| Do Not Disturb | `adb shell cmd notification set_dnd priority` (turn off with `off`) | `isDnd` true, then false |
| Game | open a game from the curated list or one with the game category | `isGameLikely` true |
| Call | make a call | `isInCall` true |
| Landscape video | play a video fullscreen in landscape | `isFullscreenLandscapeVideo` true |

Record results in `specs/004-context-gate/verification.md`.
