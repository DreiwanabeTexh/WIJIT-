# Feature Specification: Reminder scheduler (soft nudges)

**Feature Branch**: `feat/002-reminder-scheduler`

**Created**: 2026-12-08

**Status**: Draft

**Input**: User description: "Spec 002: reminder scheduler deciding when a reminder is due and whether it is soft or hard, including whether hard reminders bypass Do Not Disturb. Depends on 001."

**Owner**: Dev 2. Decisions Dx are in [`docs/roles/dev2-notes.md`](../../docs/roles/dev2-notes.md).

## Scope

- **In:** deciding, for one **soft** reminder at a given moment, whether it is due now, not due yet,
  or was missed and is too old to show (checkpoint 5).
- **Out:** hard reminders (alarm, med, event, timer): they are already scheduled natively by Dev 3's
  features and Dev 1's alarm scheduler, ring with the app closed and bypass DND (D9); storing and
  resurfacing held nudges (spec 006); running on a timer in the background engine (Dev 1 wires it).

## Decided here: hard reminders and Do Not Disturb

Hard reminders **always bypass DND** (D9). This is already how they work natively (alarm-category
sound, full-screen alarm), so nothing changes. Note for Dev 3: `AppSettings.hardRemindersBypassDnd`
exists with default `false` but nothing reads it; it should be removed or default to `true` so the
setting does not contradict the behaviour.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Nudges come at a rhythm that follows me (Priority: P1)

Water and stretch nudges come one interval after I last dealt with the previous one, so a late
"On it!" never causes a quick second nudge.

**Why this priority**: the seeded defaults (water 60 min, stretch 45 min) are interval reminders; without
this OJO never speaks.

**Independent Test**: give the scheduler a reminder, its latest instance and a time, and check the
answer, with no phone and no database.

**Acceptance Scenarios**:

1. **Given** water every 60 min last done at 10:20, **When** it is 11:19, **Then** it is not due; **When**
   it is 11:20, **Then** it is due, scheduled for 11:20 (D20).
2. **Given** a water reminder with no instance yet, created at 09:00, **When** it is 10:00, **Then** it
   is due.
3. **Given** the latest water nudge is still open (pending, shown or snoozed), **When** any time passes,
   **Then** it is not due again (the open one is still being handled).
4. **Given** the last water nudge was given up on, dropped or held at 10:00, **Then** the next is due
   at 11:00 (D20: all of these count as handled).

---

### User Story 2 - Timed nudges come at their set time (Priority: P1)

Bedtime comes at its daily time; a custom reminder comes at its time on its chosen weekdays, or once.

**Why this priority**: bedtime is a seeded default.

**Independent Test**: as US1, with daily, weekly and one-off reminders.

**Acceptance Scenarios**:

1. **Given** bedtime daily at 23:00, last handled yesterday, **When** it is 22:59, **Then** not due;
   **When** it is 23:00, **Then** due, scheduled for today 23:00.
2. **Given** a custom reminder at 08:00 on Monday and Wednesday, **When** it is Tuesday 08:00, **Then**
   not due; **When** it is Wednesday 08:00, **Then** due.
3. **Given** a one-off custom reminder at 15:00, **When** it is 15:00, **Then** due; **Given** it was
   already handled, **Then** it is never due again.

---

### User Story 3 - No water nudges after bedtime (Priority: P2)

Once my bedtime has passed, water and stretch wait until 06:00.

**Acceptance Scenarios**:

1. **Given** bedtime at 23:00 and water would be due at 23:30, **When** it is 23:30, **Then** it is not
   due; **When** it is 06:00, **Then** it is due, scheduled for 06:00 (D21).
2. **Given** no enabled bedtime reminder, **Then** water follows its interval all night (D21).
3. **Given** bedtime at 23:00, **Then** bedtime itself and timed custom reminders are not paused.

---

### User Story 4 - Missed nudges are caught up only if fresh (Priority: P2)

If my phone was off when a nudge was due, OJO shows it when I'm back only if it still makes sense.

**Acceptance Scenarios**:

1. **Given** bedtime was due at 23:00 and nothing ran until 00:30, **Then** it is due (within 2 h).
2. **Given** the same at 01:00 or later, **Then** it is *missed*: not shown (D22).
3. **Given** water was due at 11:00 (60 min interval) and nothing ran until 12:00 or later, **Then** it
   is *missed* (it expired when the next one would be due, D7).
4. **Given** a daily reminder missed for several days, **Then** only the most recent occurrence is
   considered.

### User Story 5 - Only soft reminders are scheduled here (Priority: P1)

**Acceptance Scenarios**:

1. **Given** a hard reminder (alarm, med, event, timer, or a custom marked hard), **Then** the scheduler
   never says due (it is delivered natively).
2. **Given** a disabled soft reminder, **Then** it is never due.
3. **Given** a screen-time reminder of N minutes (task B, D6), **Then** it is due once the current
   unbroken use (Dev 1's `screenOnSince`) reaches N minutes, once per session; unknown use is never due;
   after a lock and unlock a new session counts from zero. It is never *missed*.

### Edge Cases

- Bedtime set after midnight (for example 01:00): the pause runs 01:00–06:00.
- An interval due exactly at the bedtime time is paused; due exactly at 06:00 is not.
- An instance in a final state with no `actedAt` uses its `updatedAt` as the handled time.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The scheduler MUST answer one of: *not due*, *due (scheduled for T)*, *missed (was due
  at T, too old)*.
- **FR-002**: Only enabled reminders with priority *soft* MUST ever be due. Screen time is due from
  `screenOnSince` as in US5 scenario 3, and only inside its active hours (task B).
- **FR-003**: While the reminder's latest instance is pending, shown or snoozed, it MUST be *not due*.
- **FR-004**: Interval reminders MUST be due one interval after the latest instance was handled (acted,
  retracted, suppressed or dismissed), or after the reminder was created if it has none (D20).
- **FR-005**: Daily and weekly reminders MUST be due at their time of day (on their ISO weekdays for
  weekly), considering only the most recent occurrence after the last handled one.
- **FR-006**: One-off reminders MUST be due once at their time and never after an instance exists.
- **FR-007**: Interval due times falling in the pause window (bedtime time up to 06:00) MUST move to
  06:00; with no bedtime time given, there is no pause (D21).
- **FR-008**: A due time MUST become *missed* when it is older than its expiry: interval reminders at
  due + interval; bedtime and timed custom reminders at due + 2 h (D7, D22).
- **FR-009**: All time MUST come from the arguments (the caller's injected Clock); no real waiting.

### Key Entities

- **Reminder** and **ReminderInstance**: Dev 3's existing models.
- **Scheduler answer**: not due / due(scheduledFor) / missed(scheduledFor).
- **Pause window**: from the bedtime time of day to 06:00.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Tests cover due, not due, missed, soft and hard for every schedule type (checkpoint 5
  "Done when").
- **SC-002**: With the seeded defaults and a phone that is always free, OJO never nudges water or
  stretch between bedtime and 06:00, and never twice within one interval.
- **SC-003**: Every rule cites a decision (D7, D9, D20–D22) or a requirement here.

## Assumptions

- Timed soft custom reminders (daily, weekly, one-off) expire 2 h after due, like bedtime (D23).
- Interval custom reminders expire at their next due time, like water.
- The caller (the brain from spec 006, run by Dev 1) creates the instance when the answer is *due*,
  records *missed* as a dismissed instance (which also re-anchors the interval), and passes the bedtime
  time of the enabled bedtime reminder.
