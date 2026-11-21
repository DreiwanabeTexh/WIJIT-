# Dev 1: Native + Overlay

**Assigned to:** ____________ 

## What this role is
Dev 1 handles everything that touches Android. You build the overlay that makes OJO peek in over other apps without taking focus and retracts by itself after 8 to 12 seconds. You also build the context gate, which reports what the phone is doing (game open, call active, Do Not Disturb on, fullscreen video), and the progressive permission flow. You own the final wiring in `lib/main.dart` and the release APK.

**Problem to solve:** show OJO reliably over other apps, and report the phone's facts correctly.

## Specs owned
ADR-0001 (spike), **004** `context_gate`, **005** overlay engine, **009** permission flow (logic; Assets 1 builds the explanation screens).

## Folders
- You own: `android/`, `lib/platform/`, `docs/adr/`.
- Only you edit `android/app/src/main/AndroidManifest.xml`.
- Do not edit `lib/domain/` (Dev 2), `lib/data/` (Dev 3), `lib/ui/` (Assets).

## Contracts you provide
`ContextGate`, `ContextSnapshot`, `OverlayRequest` (pose, text, action label, corner). Draft in `docs/ARCHITECTURE.md`. Freeze them early: Dev 2 builds against `FakeContextGate`.

## AI instructions
- Read `AGENTS.md` and `docs/ARCHITECTURE.md` first.
- Native code **only reports facts**. All decisions stay in Dart.
- The overlay must never be focusable and must never stay up longer than 12 s.
- Never request permissions up front. Show an explanation screen first.
- Never persist or send foreground-app data off the device.
- Overlay content is a **replaceable** widget or image. Use a plain placeholder box until Assets 2 delivers the speech bubble and art.
- Follow the Spec Kit flow (`/speckit-specify` → `plan` → `tasks` → `implement`) and write the failing test first.

## Checkpoints
- [ ] **1. Environment works.** `flutter run` and `adb devices` both work; `ANDROID_HOME` is set. *Done when:* the app launches on an emulator or phone.
- [ ] **2. ADR-0001 spike decided.** Build a throwaway non-focusable window over another app, measure how heavy it is, pick the mechanism. *Done when:* `docs/adr/0001-overlay-mechanism.md` records the decision and the numbers.
- [ ] **3. `context_gate` contract frozen.** Dart interface, `FakeContextGate` with scripted snapshots, and the Kotlin side behind channel `com.wijit/context_gate` reporting real facts. *Done when:* Dart tests pass with the fake, and a real snapshot prints on a device. Tell Dev 2 the contract is frozen.
- [ ] **4. Overlay engine (Milestone 1 exit).** A debug button shows a placeholder box over another app, non-focusable, and it retracts after 8 to 12 s. *Done when:* verified manually on a device, plus a test for the retract timing.
- [ ] **5. Permission flow.** `SYSTEM_ALERT_WINDOW` and `PACKAGE_USAGE_STATS` are requested only when needed, after Assets 1's explanation screen. *Done when:* the flow works with permissions both granted and denied.
- [ ] **6. Integration + release.** Wire everything in `lib/main.dart`, run the full suite, build the release APK. *Done when:* `dart analyze`, `flutter test` and `./gradlew test` are green and the APK installs on a clean phone.

## Hand-offs
- To Dev 2: the frozen `ContextGate` contract and `FakeContextGate` (checkpoint 3).
- From Assets 2: the speech bubble and OJO art. Swap them into the overlay when ready.
- From Dev 2: the state list and the OJO state machine for poses and timing.
