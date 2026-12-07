# Feature Specification: Deferred queue and OJO's brain

**Feature Branch**: `feat/006-deferred-queue`

**Created**: 2026-12-08

**Status**: Draft

**Input**: User description: "Spec 006: deferred queue. Soft nudges suppressed during game, fullscreen video, call or DND are queued and resurface later. Depends on 001, 002, 004."

**Owner**: Dev 2. Decisions Dx are in [`docs/roles/dev2-notes.md`](../../docs/roles/dev2-notes.md).

## Scope

- **In:** the queue rules (how long a held nudge stays valid, which one comes back, when) and
  **OJO's brain**: the one class that ties the scheduler (002), the suppression policy, state machine
  and dialogue (003) to the phone (Dev 1's `ContextGate`) and the data (Dev 3's repositories). Dev 1
  runs it from `backgroundMain` by calling `tick()` on a timer.
- **Out:** the timer and wiring in `lib/background/` (Dev 1); the hub's queue screen (Assets 1, it
  already lists pending held nudges); the Milestone 2 Patrol test (checkpoint 7).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - No nudges during my game, one friendly peek after (Priority: P1) 🎯

**Acceptance Scenarios**:

1. **Given** water is due while a game runs, **When** OJO checks, **Then** no bubble appears and the
   nudge is stored in the queue with reason *game* and its expiry (D7).
2. **Given** a held nudge, **When** the first check sees the phone free, **Then** nothing shows yet;
   **When** the second check in a row sees it free, **Then** OJO peeks with a welcome-back line and the
   `happy` pose, and the queue entry is marked resurfaced (D8, D25).
3. **Given** the phone becomes busy again between the two checks, **Then** the count starts over (D25).

### User Story 2 - Only the best held nudge comes back (Priority: P1)

**Acceptance Scenarios**:

1. **Given** water, stretch and bedtime are all held, **When** the phone is free, **Then** only water
   peeks (water > stretch > bedtime > custom; newest first within a type) (D8, D12).
2. **Given** that peek happened, **Then** stretch and bedtime stay listed in the queue until they expire
   and do not peek on later checks (D11).
3. **Given** a nudge is held after that peek, **Then** it can peek after the next busy period.
4. **Given** a held nudge has expired, **Then** it is removed and never peeks (D7).

### User Story 3 - The everyday loop works end to end (Priority: P1)

**Acceptance Scenarios**:

1. **Given** water is due and the phone is free, **Then** OJO shows the bubble and the instance is
   *shown*; a tap marks it *acted*; ignoring it twice marks it *retracted*; "In a bit" marks it
   *snoozed* (spec 003 rules).
2. **Given** a stretch nudge is due while the water bubble is up, **Then** stretch waits in line and
   peeks as soon as OJO is free (D17, D24); a second water nudge is dropped.
3. **Given** the bubble cannot be shown, **Then** the nudge waits in line and is tried on the next check
   (D16, D24).
4. **Given** a reminder was missed (phone off) and is too old, **Then** it is recorded as dismissed and
   never shown (D22).
5. **Given** an instance was left open by a previous run of the app (pending, shown or snoozed, and not
   known to OJO now), **Then** it is closed as dismissed so the reminder is not stuck.

### Edge Cases

- A held nudge whose expiry is already past when it is held (for example bedtime held 2 h late) is
  dismissed instead of queued.
- A welcome-back nudge that is ignored follows the same one-retry rule (D14); if the phone is busy
  again at its retry, it is queued again.
- Screen time is never queued (D7); due while busy, it waits for a free check in the same session (D30).
- Only one bubble at a time: everything else waits in line or in the queue.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: A nudge held because the phone was busy MUST be stored with its reason and an expiry:
  interval reminders at held time + interval; bedtime and timed custom at due + 2 h (D7, D23). If that is
  not after now, it MUST be dismissed instead.
- **FR-002**: Nudges OJO holds for its own reasons (busy with another bubble, overlay failed) MUST wait
  in memory, not in the queue, and be offered when OJO is idle (D24).
- **FR-003**: A held nudge MUST only resurface after two consecutive checks that find the phone free
  (D25), and only while OJO is idle.
- **FR-004**: Exactly one held nudge MUST resurface per free period: highest kind (water > stretch >
  bedtime > custom), newest within a kind, among those queued since the last resurface (D8, D11, D12).
- **FR-005**: Expired entries MUST be purged before choosing (D7).
- **FR-006**: The brain MUST keep reminder instances in step: pending when due, shown, acted, snoozed
  (with until), retracted, suppressed when queued, dismissed when missed, dropped or orphaned.
- **FR-007**: The brain MUST read time only from the injected Clock, phone facts only from
  `ContextGate`, and data only through Dev 3's repositories; no network, nothing stored off-device.
- **FR-008**: The brain MUST be testable with `FakeContextGate`, `WijitData.inMemory()` and `FakeClock`,
  with no real waiting.
- **FR-009** (task A): The brain MUST read the user's nudge settings (`NudgeSettingsSource`) on every
  check and apply them: a busy reason holds a nudge only if its switch is on (Gaming Gate off = never);
  a soft reminder is not due outside its active hours; the tone picks the line pool (D26, D27); the
  user's pose wins by day, and OJO is sleepy at night (D28).

### Key Entities

- **Held nudge**: Dev 3's `DeferredNudge` (reminder, instance, title, reason, queuedAt, expiresAt).
- **Waiting line**: in-memory list of nudges OJO held for its own reasons.
- **Free streak**: number of consecutive checks that found the phone free.

## Success Criteria *(mandatory)*

- **SC-001**: In a simulated game session, zero soft bubbles are shown while the game runs, and the
  welcome-back bubble appears within two checks after it ends (checkpoint 6 "Done when").
- **SC-002**: After any busy period, at most one welcome-back bubble appears.
- **SC-003**: No reminder can be left stuck: every instance ends acted, snoozed, retracted, suppressed or
  dismissed.

## Assumptions

- Dev 1 calls `tick()` every 30–60 s whenever the brain runs (the scheduler needs ticks anyway, so D10's
  "only while the queue is not empty" becomes "the brain always ticks; the queue part only acts when
  there is something to show").
- Settings (corner, retract time, snooze) are read when the brain starts; a change applies on the next
  start of the background engine. The user's nudge settings (switches, tone, active hours, poses) are
  read on every check instead (FR-009).
- A held nudge never comes back outside its reminder's active hours; it stays listed and waits (D31).
  The in-memory waiting line (D24) is not checked: it only holds nudges for the length of one bubble.
- The bedtime pause (D21) uses the first enabled soft bedtime reminder's time.
