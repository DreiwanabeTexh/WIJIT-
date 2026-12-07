# Feature Specification: OJO state machine, suppression policy and dialogue

**Feature Branch**: `feat/003-ojo-fsm`

**Created**: 2026-12-07

**Status**: Draft

**Input**: User description: "Spec 003: OJO finite state machine, suppression policy and dialogue selection in pure Dart. States idle, peeking, awaitingResponse, acted, snoozed, retracted (8 to 12 s timeout), suppressed. All time from the injected Clock. Source: docs/ARCHITECTURE.md (OJO FSM, Suppression policy), docs/roles/dev2-notes.md (decisions D1-D16) and docs/roles/dev2-state-diagram.md."

**Owner**: Dev 2. Behaviour decisions are referenced as Dx and recorded in
[`docs/roles/dev2-notes.md`](../../docs/roles/dev2-notes.md). States and transitions:
[`docs/roles/dev2-state-diagram.md`](../../docs/roles/dev2-state-diagram.md).

## Scope

- **In:** the rule that says whether a soft nudge may be shown right now (suppression policy,
  checkpoint 2); OJO's states and what moves it between them for one nudge (state machine,
  checkpoint 3); which line, pose and button label OJO uses (dialogue, checkpoint 4).
- **Out:** *when* a reminder becomes due (spec 002); how held nudges are stored, expire, are ranked
  and resurface (spec 006); hard reminders (alarm, med, event, timer), which ring natively and never
  enter this machine (D9); the screen-time "screen on since" fact (Dev 1, later, D6).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - OJO stays quiet while I am busy (Priority: P1)

While I play a game, watch fullscreen video, am on a call, have Do Not Disturb on, or use an app I
put on my Quiet Apps list, OJO does not pop up with soft nudges. The nudge is held instead of lost.

**Why this priority**: it is the Milestone 2 goal ("zero soft nudges during a game") and the core
promise of being non-intrusive (constitution V).

**Independent Test**: give the policy every combination of phone facts and reminder types and check
the answer (show, or hold with the right reason), with no phone and no other component.

**Acceptance Scenarios**:

1. **Given** a game is in the foreground, **When** a water nudge is due, **Then** the answer is
   "hold" with reason *game*.
2. **Given** fullscreen video, a call, or DND is active, **When** a soft nudge is due, **Then** the
   answer is "hold" with reason *fullscreen video*, *call* or *DND* respectively.
3. **Given** the foreground app is on the Quiet Apps list, **When** a soft nudge is due, **Then** the
   answer is "hold" with reason *quiet app* (D4).
4. **Given** none of the facts say busy, **When** a soft nudge is due, **Then** the answer is "show".
5. **Given** it is unknown whether a game or fullscreen video is running, and nothing else says
   busy, **When** a soft nudge is due, **Then** the answer is "show" (D3).
6. **Given** it is unknown whether a call or DND is active, **When** a soft nudge is due, **Then**
   the answer is "hold" with reason *call* or *DND* (D3).
7. **Given** the foreground app is unknown, **When** a soft nudge is due, **Then** the Quiet Apps rule
   does not hold it (D3).
8. **Given** a game is running, **When** a hard reminder is checked, **Then** the answer is "show"
   (D9).

---

### User Story 2 - OJO peeks, and reacts to what I do (Priority: P1)

When a soft nudge may be shown, OJO peeks in with a bubble. If I tap the button, OJO reacts to it.
If I ignore the bubble, it leaves by itself and OJO tries once more later, then lets it go.

**Why this priority**: without it OJO never appears; it replaces today's debug demo nudge.

**Independent Test**: drive the state machine with a fake clock, a fake overlay and scripted taps or
timeouts, and check the state and what was asked of the overlay, with no real waiting.

**Acceptance Scenarios**:

1. **Given** OJO is idle, **When** a soft nudge is due and the policy says show, **Then** OJO asks
   the overlay to show one bubble and is *peeking*; once the overlay confirms, it is
   *awaitingResponse*.
2. **Given** OJO is idle, **When** a soft nudge is due and the policy says hold, **Then** OJO is
   *suppressed*, reports the nudge to be held with its reason, and returns to *idle*. A screen-time
   nudge is reported as dropped instead (D7).
3. **Given** a water or stretch bubble is up, **When** I tap its button, **Then** OJO is *acted*,
   then *idle* (D13).
4. **Given** a bedtime or screen-time bubble is up, **When** I tap "In a bit", **Then** OJO is
   *snoozed* until the snooze time (`defaultSnoozeMinutes`) has passed (D13).
5. **Given** a bubble is up for the first time, **When** it retracts with no tap, **Then** OJO is
   *snoozed* for one retry (D14).
6. **Given** a bubble that was already retried after an ignore, **When** it retracts again, **Then**
   OJO is *retracted*, then *idle* (D14).
7. **Given** OJO is *snoozed*, **When** the snooze time passes and the policy says show, **Then** OJO
   peeks again; **When** the policy says hold, **Then** OJO is *suppressed* and the nudge is held.
8. **Given** OJO asked the overlay to show a bubble, **When** the overlay cannot show it (for
   example, the permission was turned off), **Then** OJO is *suppressed* and the nudge is held (D16).
9. **Given** a bubble is up, **When** no tap and no retract arrive within the retract time plus a
   short safety margin, **Then** OJO treats it as retracted, so it can never get stuck.

---

### User Story 3 - OJO talks like a cheerful buddy, softer at night (Priority: P2)

Each bubble has a short, upbeat line that fits the reminder, and it does not repeat the line I saw
last time. At bedtime and from 21:00 OJO is calmer and looks sleepy.

**Why this priority**: it makes OJO feel like a pet rather than an alarm, but the app still works
with a single line per kind.

**Independent Test**: ask the dialogue selector for every reminder type, by day and at night, with a
fixed random seed, and check the line, the pose and the button label.

**Acceptance Scenarios**:

1. **Given** any soft reminder type, **When** a line is picked, **Then** a non-empty line from that
   type's pool (2–3 lines) is returned (D2).
2. **Given** the same type is picked twice in a row, **When** its pool has more than one line,
   **Then** the second line differs from the first (D2).
3. **Given** the same random seed, **When** lines are picked, **Then** the same lines come out every
   time.
4. **Given** it is daytime, **When** a water, stretch or screen-time bubble is built, **Then** the
   pose is `peek`; **Given** it is a bedtime nudge or the time is in the night window, **Then** the
   pose is `sleepy` and the line comes from the calm night pool (D5, D15).
5. **Given** a held nudge is shown after the user was busy, **When** its bubble is built, **Then**
   the pose is `happy` and the line is a welcome-back line (D8).
6. **Given** water, stretch or a soft custom reminder, **Then** the button is a "done" label;
   **given** bedtime or screen time, **Then** it is "In a bit" (D13).
7. **Given** a soft custom reminder, **When** its bubble is built, **Then** the line is the
   reminder's own title (the user wrote it).

### Edge Cases

- Several facts say busy at once (for example a game while on a call): the answer is "hold" with
  one reason, chosen by a fixed order: call, DND, game, fullscreen video, quiet app.
- A new soft nudge becomes due while a bubble is up or OJO is snoozed: if it is the same type as
  the one OJO is handling, it is dropped; if it is a different type, it is held (D17, FR-019).
- A tap or retract event arrives when OJO is not waiting for one (late or duplicate): it is ignored.
- A soft nudge tapped "In a bit" and then ignored on its re-peek: it still gets the one ignore retry
  (D14 counts ignores, not peeks).
- The night window crosses midnight: night is from 21:00 until 06:00 (D15, D18); 06:00 itself is
  day.
- A Quiet Apps list that is empty, or a foreground app that is not on it: never holds.

## Requirements *(mandatory)*

### Functional Requirements

**Suppression policy (checkpoint 2)**

- **FR-001**: The policy MUST take the phone facts, the reminder's type and priority, and the Quiet
  Apps list, and return either *show* or *hold with one reason* (game, fullscreen video, call, DND,
  quiet app).
- **FR-002**: A soft nudge MUST be held when any of these is true: game, fullscreen video, call, DND,
  or the foreground app is on the Quiet Apps list.
- **FR-003**: Unknown facts MUST be treated per D3: unknown game or video does not hold; unknown call
  or DND holds; an unknown foreground app never matches Quiet Apps.
- **FR-004**: A hard reminder MUST always get *show* (D9).
- **FR-005**: When several reasons apply, the reason MUST be picked in the fixed order: call, DND,
  game, fullscreen video, quiet app.

**State machine (checkpoint 3)**

- **FR-006**: OJO MUST have exactly these states: idle, peeking, awaitingResponse, acted, snoozed,
  retracted, suppressed, with the transitions in `dev2-state-diagram.md`.
- **FR-007**: OJO MUST show at most one bubble at a time.
- **FR-008**: A tap MUST mean *acted* for water, stretch and soft custom reminders, and *snoozed* for
  bedtime and screen time (D13).
- **FR-009**: The first ignore MUST lead to one re-peek after `defaultSnoozeMinutes`; a second
  ignore MUST lead to *retracted* (D14).
- **FR-010**: If the overlay cannot show a bubble, the nudge MUST be held (D16).
- **FR-011**: If no tap or retract arrives within the retract setting (8–12 s) plus a safety margin
  of 5 s, OJO MUST treat the bubble as retracted.
- **FR-012**: All time MUST come from the injected clock; tests MUST not wait in real time.
- **FR-019**: While OJO handles one nudge (a bubble is up or it is snoozed), a newly due soft nudge
  of the same type MUST be dropped and one of a different type MUST be held (D17).
- **FR-013**: Every held nudge MUST be reported with its reason so spec 006 can store it; a
  screen-time nudge MUST be reported as dropped, never held (D7).

**Dialogue (checkpoint 4)**

- **FR-014**: Every soft reminder type MUST have a pool of 2–3 short day lines in OJO's cheerful
  buddy voice (D1, D2), plus a calm night pool and a welcome-back pool.
- **FR-015**: The same line MUST NOT be picked twice in a row for one type when the pool has more
  than one line; picking MUST use an injected, seedable random source (constitution II).
- **FR-016**: The pose MUST be `peek` by day, `sleepy` for bedtime and in the night window (from
  21:00 up to, not including, 06:00), and `happy` for a welcome-back bubble; only the existing pose keys are used.
- **FR-017**: The button label MUST be a "done" label for water, stretch and soft custom reminders,
  and "In a bit" for bedtime and screen time.
- **FR-018**: A soft custom reminder MUST use its own title as the line.

### Key Entities

- **Phone facts**: foreground app, game likely, fullscreen video, in call, DND; each may be unknown.
- **Policy decision**: *show*, or *hold* with one reason.
- **OJO state**: one of the seven states, with the nudge it is handling and how many times it was
  ignored.
- **Bubble**: the line, the pose, the button label and the corner sent to the overlay.
- **Line pools**: per soft reminder type: day lines, night lines, welcome-back lines.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In a table covering every busy reason, every unknown fact, Quiet Apps hits and misses,
  and soft vs hard, 100% of cases give the expected decision; no soft nudge is ever shown while a
  game is known to be running.
- **SC-002**: Every transition in the state diagram is exercised by at least one test, and the whole
  suite for this spec runs in under 5 seconds with no real waiting.
- **SC-003**: A bubble is never left without an outcome: in every scenario OJO is back to idle,
  snoozed or holding within the retract time plus 5 s.
- **SC-004**: Every soft reminder type gets a line, a pose and a button label by day and by night,
  and no type shows the same line twice in a row.
- **SC-005**: Dev 2 can explain every rule in this spec from the decision log (each rule cites a
  Dx or a requirement here).

## Assumptions

- Phone facts, the overlay and its events come from Dev 1's existing contracts and test fakes; no
  native code changes are needed for this spec.
- Reminder types, priorities, settings (`overlayCorner`, `retractSeconds`, `defaultSnoozeMinutes`)
  and the Quiet Apps list come from Dev 3's existing repositories.
- The overlay already removes the bubble after 8–12 s and sends exactly one tap or retract per
  bubble; FR-011 is only a safety net.
- **Dependency (Dev 3):** D16 holds a nudge when the overlay fails, but the stored hold reasons are
  only game, fullscreen video, call, DND and quiet app. Until Dev 3 adds a reason such as "overlay
  unavailable", this spec reports that case with its own reason and spec 006 decides how to store it.
  The same applies to a nudge held because OJO was already busy (D17).
- The exact wording of each line is written with Dev 2 in checkpoint 4; this spec only fixes the
  rules for picking it.
- A soft custom reminder gets the "done" button (the AI default noted in D13; Dev 2 to confirm).
- The reason order in FR-005 is an AI default (the most serious busy reason first); it only changes
  which reason is stored, never whether the nudge is held.
