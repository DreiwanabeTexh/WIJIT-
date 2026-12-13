# Dev 1: Native + Overlay

> **2026-12-08: Dev 1's work is handed over to Dev 3.** Start with [`docs/HANDOFF.md`](../HANDOFF.md).

**Assigned to:** Dev 1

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
- Read `CONTRIBUTING.md` and `docs/ARCHITECTURE.md` first.
- Native code **only reports facts**. All decisions stay in Dart.
- The overlay must never be focusable and must never stay up longer than 12 s.
- Never request permissions up front. Show an explanation screen first.
- Never persist or send foreground-app data off the device.
- Overlay content is a **replaceable** widget or image. Use a plain placeholder box until Assets 2 delivers the speech bubble and art.
- Follow the Spec Kit flow (`/speckit-specify` → `plan` → `tasks` → `implement`) and write the failing test first.

## First step (do this before coding each spec)
Checkpoints 1 and 2 need no spec. Before checkpoint 3 and 4, write the spec with Spec Kit, then plan, tasks, implement:
```
/speckit-specify Spec 004: context_gate native bridge. Dart interface ContextGate + ContextSnapshot + OverlayRequest, FakeContextGate with scripted snapshots, and a Kotlin implementation behind MethodChannel "com.wijit/context_gate" that reports facts only (foreground package, isGameLikely, fullscreen landscape video, in call, DND). Use feature number 004 and short name context-gate. Source: docs/ARCHITECTURE.md (ContextGate contract), docs/PRD.md.
```
```
/speckit-specify Spec 005: corner overlay engine. Shows a non-focusable translucent overlay anchored bottom-left or bottom-right over other apps and auto-retracts after 8 to 12 seconds. Content is a replaceable widget. Use feature number 005 and short name overlay-engine. Depends on 004 and docs/adr/0001-overlay-mechanism.md.
```
Later: spec 009 (permission flow) the same way. **Spec numbers must match `ROADMAP.md`.** Spec Kit auto-numbers specs, and parallel branches would all become `001`. Always tell it the number explicitly (for example "use feature number 004 and short name context-gate"; the script supports `-Number`).

## Checkpoints
- [x] **1. Environment works.** `flutter run` and `adb devices` both work; `ANDROID_HOME` is set. *Done when:* the app launches on an emulator or phone.
- [x] **2. ADR-0001 spike decided.** Build a throwaway non-focusable window over another app, measure how heavy it is, pick the mechanism. *Done when:* `docs/adr/0001-overlay-mechanism.md` records the decision and the numbers.
- [x] **3. `context_gate` contract frozen.** Dart interface, `FakeContextGate` with scripted snapshots, and the Kotlin side behind channel `com.wijit/context_gate` reporting real facts. *Done when:* Dart tests pass with the fake, and a real snapshot prints on a device. Tell Dev 2 the contract is frozen.
- [x] **4. Overlay engine (Milestone 1 exit).** A debug button shows a placeholder box over another app, non-focusable, and it retracts after 8 to 12 s. *Done when:* verified manually on a device, plus a test for the retract timing.
- [x] **5. Permission flow.** `SYSTEM_ALERT_WINDOW` and `PACKAGE_USAGE_STATS` are requested only when needed, after Assets 1's explanation screen. *Done when:* the flow works with permissions both granted and denied.
- [x] **6. Integration + release.** Wire everything in `lib/main.dart`, run the full suite, build the release APK. *Done when:* `dart analyze`, `flutter test` and `./gradlew test` are green and the APK installs on a clean phone.

## Hand-offs
- To Dev 2: the frozen `ContextGate` contract and `FakeContextGate` (checkpoint 3).
- From Assets 2: the speech bubble and OJO art. Swap them into the overlay when ready.
- From Dev 2: the state list and the OJO state machine for poses and timing.

## Status (updated 2026-11-21): Dev 1 is complete
All six checkpoints are done and merged, and the follow-ups too (Patrol overlay test, background-survival checks, release signing, review checklist). Specs delivered: 004 context gate, 005 overlay engine, 009 permission flow, 011 background service. Evidence and limits are in each spec's `verification.md`.

**Still open for Dev 1:**
- **Done since this list was written:** spec 012 (alarms that ring with the app closed, restart after reboot, and background mode restored after reboot) is built and verified; see `specs/012-alarms/`. Spec 013 (installed apps list for Quiet Apps: `InstalledApps` contract + fake in `lib/platform/`) is done too. Only the Quiet Apps *screen* (Assets 1), its storage (Dev 3) and the rule (Dev 2) remain, plus Dev 2's logic for showing queued nudges after a game ends (design note in her role file; no Dev 1 work left there).
- **Final wiring and the final release build.** Blocked until Dev 2's brain, Dev 3's data layer and the Assets screens are merged. Plug the scheduler and OJO state machine into `lib/background/background_entrypoint.dart` (`backgroundMain`) and the view-models into the screens; then follow `docs/RELEASE.md`.
- **A real call check.** In-call and fullscreen-video logic is verified only through a debug harness; a real call (for example a Zoom or Meet meeting joined alone) is still to do. See `specs/004-context-gate/verification.md`.
- **Review gate.** Use `docs/REVIEW_CHECKLIST.md` on every teammate pull request.
- **Other phones.** Tested on one Android 15 phone and an Android 17 emulator only.

**What already exists for the other roles (built by Dev 1, so nobody redoes it):**
- **Dev 2:** the `ContextGate` contract with `FakeContextGate`, bubble events, and the background Dart entrypoint where the brain runs (`specs/004-context-gate/contracts/context-gate-channel.md`). The state machine, suppression policy, scheduler and queue are untouched and are Dev 2's to write.
- **Dev 3:** nothing in `lib/data/`. The foreground service (spec 011) and the alarm path (spec 012: `AlarmScheduler` in `lib/platform/`, contract in `specs/012-alarms/contracts-alarms-channel.md`) already exist, so the hard-reminder research note can build on them; alarms and medication call `schedule`.
- **Assets 1:** a minimal app shell and permission explanation screens (`lib/main.dart`, `lib/ui/onboarding/`) with the graded hierarchy; restyle them, keep `PermissionViewModel`.
- **Assets 2:** a placeholder speech bubble (`lib/overlay/overlay_entrypoint.dart`, `PlaceholderBubble`) that keeps `Container -> Row -> (Text, Button)`; replace it, keeping its three inputs (text, action label, callback).
