# Tasks: Corner Overlay Engine (spec 005)

Test first for every task: write it, watch it fail for the right reason, then the minimum code.

## Dart
- [ ] **T1 OverlayEvent + stream on the contract.** Tests: `fake_context_gate_test.dart` (a test can emit events and a listener receives them in order); `method_channel_context_gate_test.dart` (a native-to-Dart `overlayEvent` call with `actionTapped` / `retracted` arrives on `overlayEvents`; an unknown value is ignored); `platform_purity_test.dart` includes `overlay_event.dart`.
- [ ] **T2 Placeholder bubble + overlay entrypoint.** Test `test/overlay/placeholder_bubble_test.dart`: shows text and the action label; tapping the button calls the callback; hierarchy is `Container -> Row -> (Text, button)`.

## Kotlin
- [ ] **T3 OverlayLifecycle.** Test `OverlayLifecycleTest.kt` with a fake scheduler: default retract is inside 8-12 s; requested time is clamped to 8-12 s; show attaches then retract fires `RETRACTED` and detaches; `hide` cancels the timer and fires no later event; second `show` replaces and restarts the timer; tap and timer racing give exactly one end-event.
- [ ] **T4 OverlayController + handler wiring.** `showOverlay` refuses with `no_overlay_permission` when the permission is off; otherwise creates the window and the engine; `hideOverlay` and retract destroy the engine; events go to Dart. Proof: `flutter build apk` succeeds, then T6.

## Wire-up
- [ ] **T5 main.dart import + debug screen.** `lib/main.dart` imports the entrypoint library; `tool/overlay_debug.dart` has a "show OJO" button and an event log.

## Device proof
- [ ] **T6 Verify on the phone.** Corner left/right over another app, other app keeps focus, retract time, tap event, retracted event, replace, hide, permission off, memory before/after (release). Record in `verification.md`.
- [ ] **T7** `dart analyze`, `flutter test`, `./gradlew test` green; tick checkpoint 4; update the spec 004 contract file (additive change) and tell Dev 2.
