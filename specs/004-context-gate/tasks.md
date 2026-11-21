# Tasks: Context Gate (spec 004)

Each task names the failing test that proves it. Write the test, run it, watch it fail for the right reason, then write the minimum code. One task per commit.

## Dart contract (pure Dart, no device)
- [x] **T1 ContextSnapshot.** Test `test/platform/context_snapshot_test.dart`: `unavailable()` has all five fields null; value equality; `fromMap`/`toMap` round-trip keeping `null` as `null`; a missing key reads as null. Code: `lib/platform/context_snapshot.dart`.
- [x] **T2 OverlayRequest + OverlayCorner.** Test `test/platform/overlay_request_test.dart`: value equality; `toMap` has `pose`, `text`, `actionLabel`, `corner` (corner as its name). Code: `lib/platform/overlay_request.dart`.
- [x] **T3 ContextGate interface + FakeContextGate.** Test `test/platform/fake_context_gate_test.dart`: snapshots come back in script order and the last repeats; empty script returns `unavailable()`; `showOverlay` and `hideOverlay` are recorded; permission flags start as given, request calls are counted and can be flipped by the test. Code: `lib/platform/context_gate.dart`, `lib/platform/fake_context_gate.dart`.
- [x] **T4 MethodChannelContextGate.** Test `test/platform/method_channel_context_gate_test.dart` with a mocked channel: `snapshot` parses the native map including nulls; a `PlatformException` or missing native side gives `unavailable()`; permission checks map to bool and default to false on failure; `showOverlay` sends the request map; `requestOverlayPermission` and `requestUsageAccess` invoke the right methods. Code: `lib/platform/method_channel_context_gate.dart`.
- [x] **T5 Purity check.** Test: `context_snapshot.dart`, `overlay_request.dart`, `context_gate.dart`, `fake_context_gate.dart` contain no `package:flutter` import (so `lib/domain/` can use them). Implemented as a small test reading the files.

## Kotlin (thin bridge)
- [x] **T6 GameDetector.** Test `GameDetectorTest.kt` (`./gradlew test`): category-game app is a game; curated package is a game; other app is not; null package gives null. Code: `GameDetector.kt` plus the test-only `junit` dependency in `android/app/build.gradle.kts`.
- [x] **T7 ContextGateHandler.** Reads the facts per `research.md` and answers every method in `contracts/context-gate-channel.md`; `showOverlay` and `hideOverlay` answer "not implemented". Registered from `MainActivity.configureFlutterEngine` and constructed from the application context (no Activity needed). Manifest: `PACKAGE_USAGE_STATS` (with `tools:ignore="ProtectedPermissions"`). Proof: `./gradlew test` and `flutter build apk --debug` succeed; behaviour is proven on the phone in T9.

## Device proof
- [x] **T8 Probe screen.** `tool/context_gate_probe.dart`: a tiny `main()` that prints a snapshot every 3 s, 5 times. Dev-only.
- [x] **T9 Verify on the phone** using `quickstart.md`; record results in `verification.md`. Checks not possible without special setup are listed honestly as not verified.

## Finish
- [x] **T10** `dart analyze` clean, `flutter test` green, `./gradlew test` green. Tick checkpoint 3 in `docs/roles/dev1-native-overlay.md` and tell Dev 2 the contract is frozen.
