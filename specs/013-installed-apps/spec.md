# Feature Specification: Installed apps list (for the Quiet Apps blocklist)

**Feature Branch**: `feat/013-installed-apps`

**Created**: 2026-11-22

**Status**: Implemented (see verification.md)

**Input**: The PRD's Quiet Apps blocklist (apps during which soft nudges stay quiet) needs the list of apps on the phone so the user can pick from it. Only native Android can read it. This spec provides ONLY that list; the Quiet Apps screen is Assets 1's, the storage is Dev 3's (`quiet_apps` table), the suppression rule is Dev 2's. Approved by the lead (2026-11-22).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The app can list the apps the user can open (Priority: P1)

The app asks for the list and gets every app that has a launcher icon (the ones a user would think of as "an app"), each with its readable name and its identifier, sorted by name. WIJIT itself is not in the list.

**Independent Test**: On the phone, request the list; it contains well-known apps (Settings), does not contain WIJIT, is sorted by name, and has no duplicates.

**Acceptance Scenarios**:
1. **Given** apps are installed, **When** the list is requested, **Then** each launchable app appears once with its name and identifier, sorted by name ignoring upper/lower case.
2. **Given** the list, **When** it is read, **Then** WIJIT itself is not in it.
3. **Given** the same app appears under several launcher entries, **Then** it is listed once.

### User Story 2 - Games are marked so the screen can suggest them (Priority: P1)

Each entry says whether the app is likely a game, using the same rule as the context gate (Android's game category or the curated list), so the screen can offer "add all games" and the user does not have to hunt for them.

**Acceptance Scenarios**:
1. **Given** a game app, **When** listed, **Then** it is marked as likely a game.
2. **Given** an ordinary app, **When** listed, **Then** it is not marked.
3. **Given** the category cannot be read, **Then** the mark is "unknown", not "no".

### User Story 3 - Build the screen without a phone (Priority: P1)

Assets 1 and Dev 2/Dev 3 use a fake list in tests and widget tests, so nobody waits for a device.

**Acceptance Scenarios**:
1. **Given** a fake with a list, **When** the app asks, **Then** it gets that list.
2. **Given** the native side fails or is missing, **Then** the app gets an empty list and does not crash.

### Edge Cases
- Hundreds of apps: the list is built off the main thread so the screen does not freeze.
- An app with an empty name: its identifier is shown as the name.
- A device where launcher apps are hidden by Android: returns whatever is visible; never crashes.

## Requirements *(mandatory)*
- **FR-001**: The system MUST return every launchable app as {package, name, likely-game}.
- **FR-002**: The list MUST be sorted by name (case-insensitive), without duplicates, and without WIJIT itself.
- **FR-003**: The likely-game mark MUST use the context gate's rule (`GameDetector`) and be `null` when it cannot be determined.
- **FR-004**: The list MUST be read on demand and never stored, logged or sent anywhere by this feature (the user's later picks are stored by Dev 3).
- **FR-005**: It MUST NOT need a broad "see all apps" permission; the existing launcher-app visibility rule is enough.
- **FR-006**: The Dart contract MUST be pure Dart with a fake; a native failure MUST give an empty list.
- **FR-007**: The list is built off the main thread.

### Key Entities
- **Installed app**: package identifier, display name, likely-game (true, false or unknown).

## Success Criteria *(mandatory)*
- **SC-001**: On the phone, the list contains Settings and a known game, does not contain WIJIT, is sorted, and has no duplicate identifiers.
- **SC-002**: A known curated game on the phone is marked as likely a game.
- **SC-003**: Building and sorting the list is covered by automated tests that need no device.
- **SC-004**: Requesting the list does not freeze the screen (it is built off the main thread) and typically returns in under a second on the phone; the screen should show a loading state.

## Assumptions
- Icons are not included (they are heavy over the channel); add later if the screen needs them.
- The list covers apps with a launcher entry only; background-only system packages are intentionally left out.
- Dev 1 owns the native method and the contract; Assets 1 builds the screen, Dev 3 stores the user's picks, Dev 2 applies the rule.
