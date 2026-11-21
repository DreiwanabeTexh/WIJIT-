# Feature Specification: Progressive Permission Flow

**Feature Branch**: `feat/009-permission-flow`

**Created**: 2026-11-21

**Status**: Implemented (see verification.md)

**Input**: Spec 009: progressive permission onboarding for the overlay permission (SYSTEM_ALERT_WINDOW) and usage access (PACKAGE_USAGE_STATS): a plain-language explanation first, then the system settings screen, then a re-check when the user returns; the app keeps working if the user says no. Solo scope: Dev 1 also builds minimal explanation screens and the app shell that hosts them, which Assets 1 can restyle.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Understand before granting (Priority: P1)

The user sees the two permissions, each with a short plain-language reason ("OJO needs to appear over other apps", "OJO needs to know which app is in front so it stays quiet while you play"). Nothing is requested until the user chooses to continue from that explanation.

**Why this priority**: Constitution VI and the project's privacy promise.

**Independent Test**: Open the app and check no system settings screen opened by itself; tap a permission, read the explanation, and check settings open only after pressing Continue.

**Acceptance Scenarios**:
1. **Given** a fresh install, **When** the app opens, **Then** no permission is requested and both permissions show as "not granted".
2. **Given** the permissions list, **When** the user taps one, **Then** an explanation appears with "Continue" and "Not now".
3. **Given** the explanation, **When** the user presses Continue, **Then** the matching system settings screen opens.
4. **Given** the explanation, **When** the user presses Not now, **Then** nothing is requested and the app keeps working.

### User Story 2 - Come back and see the result (Priority: P1)

After the user grants or refuses in the system settings and returns to the app, the app re-checks and shows the true state.

**Independent Test**: Grant the permission in settings, return, and see it marked granted; return without granting and see it still not granted, with no crash.

**Acceptance Scenarios**:
1. **Given** the user went to settings and granted the permission, **When** they return, **Then** it shows as granted.
2. **Given** the user returned without granting, **When** the app resumes, **Then** it shows as not granted and the app is still usable.

### User Story 3 - Works with or without each permission (Priority: P2)

Without the overlay permission OJO cannot appear; without usage access OJO cannot tell a game is running. The app says so plainly and keeps everything else working.

**Acceptance Scenarios**:
1. **Given** the overlay permission is missing, **When** the user tries to show OJO, **Then** the app explains that the permission is needed instead of failing silently.
2. **Given** usage access is missing, **When** the app opens, **Then** it shows that game detection is off, with no crash.

### Edge Cases
- User revokes a permission in system settings while the app is in the background: the next resume shows the new state.
- User presses Continue twice quickly: settings open once.
- The system settings screen cannot be opened: the app stays on the explanation without crashing.

## Requirements *(mandatory)*

- **FR-001**: The app MUST NOT request any permission on its own; a request happens only after the user presses Continue on that permission's explanation.
- **FR-002**: Each permission MUST have a plain-language explanation of why it is needed and what OJO does with it.
- **FR-003**: The flow MUST offer "Not now" on every explanation and MUST keep working when a permission is missing.
- **FR-004**: The app MUST re-check both permissions every time it returns to the foreground after the user was sent to settings.
- **FR-005**: The flow MUST show each permission's current state (granted or not granted).
- **FR-006**: Missing overlay permission MUST be explained when the user tries to show OJO (the gate refuses; the app shows why).
- **FR-007**: The flow's logic MUST be testable with `FakeContextGate` and no device.
- **FR-008**: Pressing Continue repeatedly MUST open settings at most once until the user returns.
- **FR-009**: The shell screen that hosts the flow MUST keep the graded hierarchy `MyApp -> MaterialApp -> MyHomePage -> Scaffold`.

### Key Entities
- **Permission state**: overlay granted or not; usage access granted or not.
- **Explanation**: title, plain reason, what happens if refused.

## Success Criteria *(mandatory)*
- **SC-001**: On a fresh install, 0 permission requests happen before the user presses Continue (checked in tests and on the phone).
- **SC-002**: On the phone, granting each permission through the flow shows "granted" on return in 100% of trials; refusing shows "not granted" with no crash.
- **SC-003**: The flow logic is covered by automated tests that run in under 2 seconds with no device.

## Assumptions
- Assets 1 later restyles the screens; the view-model and flow logic stay as they are.
- Usage access can be granted only through system settings; for testing it is toggled with `adb`.
- The app shell here is minimal (permissions list and a "show OJO" test button); the real hub is spec 007.
- Dev 1 is covering the Assets 1 explanation screens and shell for now because the other members are not working yet.
- Update (spec 011): a third permission, Notifications, was added to this flow because the background-mode notice is hidden without it.
