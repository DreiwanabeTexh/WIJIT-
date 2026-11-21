# Feature Specification: Context Gate

**Feature Branch**: `feat/004-context-gate`

**Created**: 2026-11-21

**Status**: Implemented (see verification.md)

**Input**: User description: "Spec 004: context_gate native bridge. Dart interface ContextGate + ContextSnapshot + OverlayRequest, FakeContextGate with scripted snapshots, and a Kotlin implementation behind MethodChannel `com.wijit/context_gate` that reports facts only (foreground package, isGameLikely, fullscreen landscape video, in call, DND)."

## User Scenarios & Testing *(mandatory)*

The "users" of this feature are the rest of the app (OJO's decision logic and the overlay) and the teammates building them. The end user benefits indirectly: OJO knows when the phone is busy and stays quiet.

### User Story 1 - Know whether the phone is busy (Priority: P1)

When a nudge is about to be shown, the app asks the context gate "what is the phone doing right now?" and gets one snapshot: which app is in the foreground, whether it is likely a game, whether a fullscreen landscape video is playing, whether a call is active, and whether Do Not Disturb is on. The gate only reports facts. It never decides whether to suppress a nudge.

**Why this priority**: This is the data behind the core promise "no soft nudges during a game, fullscreen video, call or DND". Nothing in Milestone 2 works without it.

**Independent Test**: On a real phone, put a known game in the foreground, ask for a snapshot, and check that it reports a game. Repeat with a fullscreen landscape video, an active call, and Do Not Disturb on.

**Acceptance Scenarios**:

1. **Given** a known game is in the foreground, **When** a snapshot is requested, **Then** it reports the game's package and says a game is likely.
2. **Given** an app that is neither a game nor video is in the foreground, **When** a snapshot is requested, **Then** it reports that app and says no game, no fullscreen video, no call and no Do Not Disturb.
3. **Given** a video is playing fullscreen in landscape, **When** a snapshot is requested, **Then** it says fullscreen landscape video is active.
4. **Given** a call is active, **When** a snapshot is requested, **Then** it says a call is active.
5. **Given** Do Not Disturb is on, **When** a snapshot is requested, **Then** it says Do Not Disturb is on.

---

### User Story 2 - Build and test the logic without a phone (Priority: P1)

A teammate building OJO's brain (Dev 2) uses a fake context gate that returns snapshots from a script they write (for example "game, then idle, then call"). All suppression and queue logic can be tested on a laptop with no device.

**Why this priority**: It lets Dev 2 start on day 1 and keeps the logic testable, as the constitution requires.

**Independent Test**: In a plain Dart test, script three snapshots into the fake and check they come back in order, and that overlay show/hide requests are recorded.

**Acceptance Scenarios**:

1. **Given** a fake with a scripted list of snapshots, **When** snapshots are requested repeatedly, **Then** they are returned in script order, and the last one repeats once the script is exhausted.
2. **Given** a fake, **When** the app asks to show or hide an overlay, **Then** the request is recorded so a test can inspect it.
3. **Given** the fake, **When** tests run, **Then** no device, emulator or Android code is needed.

---

### User Story 3 - Check and request the two permissions (Priority: P2)

The app can ask whether the overlay permission and the usage-access permission are granted, and can send the user to the right system settings screen to grant them. The gate never asks on its own: the app decides when, after an explanation screen.

**Why this priority**: Needed for the real app, but the facts and the fake come first. The explanation screens are built separately (spec 009).

**Independent Test**: On a phone with each permission off, check that the gate reports "not granted"; trigger the request and check the matching settings screen opens; after granting, check it reports "granted".

**Acceptance Scenarios**:

1. **Given** the overlay permission is off, **When** the app asks, **Then** the gate says it is not granted.
2. **Given** the app requests usage access, **When** the request runs, **Then** the system usage-access settings screen opens.
3. **Given** a permission has just been granted in settings, **When** the app asks again, **Then** the gate says it is granted.

---

### User Story 4 - Show and hide the overlay through the same gate (Priority: P3)

The gate exposes "show overlay" (with a request: pose, text, action label, corner) and "hide overlay" as part of the same contract, so the fake can record them and the app has one place to talk to the native side. The actual overlay window behaviour (non-focusable, retract after 8 to 12 s) is built in spec 005.

**Why this priority**: Only the contract and the fake record belong here; the real behaviour comes later.

**Independent Test**: Call show with a request on the fake and check it is recorded with all four fields; call hide and check that is recorded.

**Acceptance Scenarios**:

1. **Given** an overlay request with pose, text, action label and corner, **When** show is called on the fake, **Then** the request is recorded unchanged.
2. **Given** an overlay is showing on the fake, **When** hide is called, **Then** the hide is recorded.

---

### Edge Cases

- **Usage access not granted:** the foreground app and game status cannot be known. The snapshot MUST say these facts are unavailable instead of guessing "not busy".
- **Do Not Disturb, call or video checks fail or are unsupported on the device:** each unavailable fact is marked unavailable, and the rest of the snapshot is still returned.
- **Foreground app changes while a snapshot is being read:** the snapshot reflects one consistent moment, not a mix of two apps.
- **A game that is on no list and mislabels itself:** it will be missed by the gate. The user's Quiet Apps list (handled in the suppression policy, not here) is the fallback.
- **App is in the background with no Activity:** the gate must still answer (the overlay appears while other apps are on screen).
- **Permission denied after being requested:** the app keeps working, and the gate keeps reporting those facts as unavailable.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The gate MUST return a snapshot containing: foreground app identifier, game-likely, fullscreen-landscape-video active, call active, and Do Not Disturb on.
- **FR-002**: A snapshot MUST mark any fact it could not determine as unavailable, and MUST NOT report an unknown fact as "not busy".
- **FR-003**: The game-likely fact MUST be true when the foreground app is labelled a game by the system OR appears on a built-in curated list of popular games.
- **FR-004**: The gate MUST read the state only when asked (on demand). It MUST NOT poll continuously in the background.
- **FR-005**: The gate MUST only report facts. It MUST NOT decide whether a nudge is suppressed.
- **FR-006**: The foreground-app information MUST stay on the device, be held in memory only, and never be saved to storage or sent anywhere.
- **FR-007**: The gate MUST report whether the overlay permission and the usage-access permission are granted.
- **FR-008**: The gate MUST be able to open the matching system settings screen for each permission, and MUST NOT request a permission on its own.
- **FR-009**: The contract MUST include "show overlay" with a request (pose, text, action label, corner) and "hide overlay". The real overlay behaviour is out of scope here (spec 005).
- **FR-010**: A fake gate MUST exist that returns a scripted sequence of snapshots, repeats the last one when the script runs out, and records show/hide overlay calls.
- **FR-011**: The fake and the contract MUST work in plain automated tests with no device and no Android code.
- **FR-012**: The real gate MUST work while the app has no visible screen.

### Key Entities

- **Context snapshot**: one reading of the phone's state: foreground app identifier, game-likely, fullscreen-landscape-video, in-call, Do Not Disturb, each of which may be marked unavailable.
- **Overlay request**: what to show: pose, short text, action label, and the corner (bottom-left or bottom-right).
- **Permission status**: granted or not granted, for the overlay permission and for usage access.
- **Curated game list**: a short built-in list of popular game app identifiers used alongside the system's category.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every suppression scenario (game, fullscreen video, call, Do Not Disturb, and combinations) can be run in automated tests on a laptop with no device.
- **SC-002**: On the test phone, with a known game in the foreground, a requested snapshot reports a game in 10 out of 10 trials.
- **SC-003**: On the test phone, each of fullscreen landscape video, an active call, and Do Not Disturb is reported correctly in 10 out of 10 trials.
- **SC-004**: With usage access denied, the app does not crash, and every affected fact is marked unavailable in 100% of trials.
- **SC-005**: While no snapshot is being requested, the gate causes no background activity (no timers or polling).
- **SC-006**: Dev 2 can write their first suppression test against the fake on the day the contract is frozen.

## Assumptions

- Facts are read on demand when a nudge is due, not on a timer; this saves battery and matches the architecture draft.
- "Call active" includes ordinary phone calls and app-based calls that the system reports as an active call.
- "Fullscreen landscape video" means the foreground app is shown fullscreen in landscape while media is playing.
- "Do Not Disturb on" means the system's interruption setting is anything stricter than "allow all".
- Game detection uses both the system's game category and a small curated list (decided by the lead on 2026-11-21).
- The user's Quiet Apps blocklist is handled by Dev 2's suppression policy, not by this gate.
- The communication channel name is fixed by the project proposal as `com.wijit/context_gate`.
- Android only; the overlay mechanism (hybrid, ADR-0001) is decided, but building it is spec 005.
- The permission explanation screens are spec 009 (Assets 1 builds the screens, Dev 1 the logic).
- Dev 1 owns this spec; Dev 2 depends on its frozen contract and the fake.
