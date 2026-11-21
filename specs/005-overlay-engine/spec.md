# Feature Specification: Corner Overlay Engine

**Feature Branch**: `feat/005-overlay-engine`

**Created**: 2026-11-21

**Status**: Implemented (see verification.md)

**Input**: User description: "Spec 005: corner overlay engine. Shows a non-focusable translucent overlay anchored bottom-left or bottom-right over other apps and auto-retracts after 8 to 12 seconds. Content is a replaceable widget. Depends on 004 and docs/adr/0001-overlay-mechanism.md (hybrid: native window hosting a short-lived second Flutter engine)."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - OJO peeks over another app and leaves by itself (Priority: P1)

While the user is using some other app, the app asks the context gate to show an overlay. A small translucent bubble with a short message and one action button appears in the chosen bottom corner, on top of the other app. The user's app keeps working normally (it keeps focus). If the user ignores the bubble, it disappears on its own after about 10 seconds.

**Why this priority**: This is the product's core experience and the Milestone 1 exit.

**Independent Test**: Trigger the overlay from a debug screen, switch to another app, and check that the bubble is visible in the right corner, the other app stays focused, and the bubble is gone after the retract time with nobody touching it.

**Acceptance Scenarios**:

1. **Given** the overlay permission is granted and another app is in front, **When** the app shows an overlay request for the bottom-left corner, **Then** a translucent bubble with the request's text and action label appears bottom-left over that app.
2. **Given** the same, **When** the request names the bottom-right corner, **Then** the bubble appears bottom-right.
3. **Given** the bubble is showing, **When** nobody touches it, **Then** it disappears on its own within 8 to 12 seconds, and never stays longer than 12 seconds.
4. **Given** the bubble is showing, **When** the user keeps using the other app, **Then** that app keeps keyboard and window focus (the bubble never takes focus).

---

### User Story 2 - Tap the action and tell the app (Priority: P1)

The user taps the one action button (for example "In a bit"). The bubble disappears right away, and the app is told the action was tapped so OJO's logic can react (for example snooze). When the bubble leaves by itself, the app is told that too.

**Why this priority**: Without the tap and retract events, OJO's logic cannot tell "ignored" from "answered".

**Independent Test**: Show an overlay, tap the button, and check that the bubble disappears and the app receives an "action tapped" event; show again, wait, and check the app receives a "retracted" event.

**Acceptance Scenarios**:

1. **Given** the bubble is showing, **When** the user taps the action button, **Then** the bubble disappears immediately and the app receives an action-tapped event.
2. **Given** the bubble is showing, **When** the retract time passes untouched, **Then** the bubble disappears and the app receives a retracted event.
3. **Given** the bubble is showing, **When** the app asks to hide it, **Then** the bubble disappears and no later event is sent for that bubble.

---

### User Story 3 - Only one bubble, no leftovers (Priority: P2)

At most one bubble is on screen. Asking for a new one replaces the old one and restarts the retract time. After a bubble is gone, nothing of it is left running (no leaked window, no idle engine).

**Why this priority**: Protects battery, memory and the "never annoying" promise.

**Independent Test**: Show twice quickly and check only one bubble is visible and it leaves 10 seconds after the second request; after it leaves, memory returns to roughly the level before.

**Acceptance Scenarios**:

1. **Given** a bubble is showing, **When** a second request arrives, **Then** the first is replaced and the retract time restarts.
2. **Given** a bubble has left, **When** memory is measured, **Then** it is close to the level before the bubble (ADR-0001: about +6 MB residual in release builds).

---

### User Story 4 - No permission, no bubble, no crash (Priority: P2)

If the overlay permission has not been granted, asking to show a bubble does nothing visible and the app is told it was refused. The app never crashes and never asks for the permission by itself.

**Why this priority**: Progressive permissions (constitution VI) and robustness.

**Independent Test**: Revoke the permission, ask to show a bubble, and check that nothing appears and the app receives a "permission missing" refusal.

**Acceptance Scenarios**:

1. **Given** the overlay permission is off, **When** the app asks to show a bubble, **Then** nothing appears and the request is refused with a clear reason.

---

### Edge Cases

- A tap and the retract timer happening at nearly the same moment: exactly one event is sent.
- A hide request when nothing is showing: nothing happens, no error.
- The overlay content cannot start: no bubble is left on screen and the app is told the show failed.
- The device is rotated or the screen is small: the bubble stays inside the screen width.
- The app's main screen is closed while a bubble is showing: the bubble still retracts on time (it must never get stuck).
- Showing a bubble when the app has no running Dart code (app fully closed) is **out of scope** here (see Assumptions).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The engine MUST show a translucent bubble anchored to the bottom-left or bottom-right corner, as named in the overlay request, on top of other apps.
- **FR-002**: The bubble MUST NOT take window or keyboard focus from the app underneath.
- **FR-003**: The bubble MUST retract by itself after a fixed time inside 8 to 12 seconds (default 10 s), and MUST never remain longer than 12 seconds.
- **FR-004**: The bubble MUST show the request's text and exactly one action button labelled with the request's action label.
- **FR-005**: Tapping the action button MUST remove the bubble immediately and report an "action tapped" event to the app.
- **FR-006**: When the bubble retracts on its own, the engine MUST report a "retracted" event to the app.
- **FR-007**: Hiding on request MUST remove the bubble and MUST NOT send a later event for it.
- **FR-008**: At most one bubble exists; a new request replaces the current one and restarts the retract time.
- **FR-009**: The bubble's content MUST be a replaceable Flutter widget following the hierarchy Container -> Row -> (Text, Button), so the final speech bubble (built separately) can be dropped in without changing the engine.
- **FR-010**: The bubble's Flutter engine MUST be created only when a bubble is shown and destroyed when it leaves (ADR-0001).
- **FR-011**: Without the overlay permission, a show request MUST be refused with a clear reason, MUST NOT crash, and MUST NOT ask for the permission.
- **FR-012**: The app MUST be able to listen to overlay events through the context gate contract (spec 004), and the fake gate MUST be able to simulate them in tests.
- **FR-013**: The retract timing rule (default inside 8 to 12 s, hard cap 12 s, restart on replace, cancel on hide) MUST be covered by automated tests that do not wait in real time.

### Key Entities

- **Overlay request**: pose, text, action label, corner (from spec 004).
- **Overlay event**: either "action tapped" or "retracted".
- **Retract rule**: the fixed time the bubble stays before leaving (default 10 s, always within 8 to 12 s).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On the test phone, a bubble shown over another app appears in the requested corner in 10 of 10 trials.
- **SC-002**: In every trial the other app keeps focus, and an untouched bubble is gone between 8 and 12 seconds after it appeared.
- **SC-003**: Tapping the action removes the bubble in under 1 second and the app receives exactly one event.
- **SC-004**: After a bubble leaves, the app's memory returns to within about 10 MB of the level before it appeared (release build).
- **SC-005**: With the permission revoked, 0 bubbles appear and 0 crashes occur in 10 of 10 trials.
- **SC-006**: The retract timing rules pass in automated tests that run in under 1 second.

## Assumptions

- The bubble content is a placeholder following the required hierarchy; Assets 2 replaces it with the final speech bubble and art.
- The bubble is triggered from the running app (Dart code alive). Showing it when the app is fully closed needs a background-running component (a foreground service hosting Dart code). That is a separate decision with its own permission and notification, tied to the hard-reminder research (Dev 3 checkpoint 6), and is NOT part of this spec.
- A tap only dismisses the bubble and reports the event; what OJO does next (snooze, mark done) is Dev 2's logic.
- The retract time is fixed at 10 s for now; making it configurable is not required (any change must stay inside 8 to 12 s).
- Hybrid mechanism per ADR-0001; the permission is granted outside this feature (spec 009 / settings).
- Dev 1 owns this spec; the context-gate contract (spec 004) gains one additive item, an overlay-events stream, announced to Dev 2.
