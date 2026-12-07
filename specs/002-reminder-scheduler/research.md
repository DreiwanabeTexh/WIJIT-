# Research: spec 002

## R1. The caller passes the data in
- **Decision:** `decide(reminder, latest, now, {bedtimeMinutes})`; no repository inside.
- **Rationale:** a pure function is tested with plain values (FR-009); the brain (spec 006) already reads
  the repositories.
- **Alternative:** the scheduler queries `ReminderRepository` (needs async fakes for every test).

## R2. "Handled at" for an instance
- **Decision:** a final instance (acted, retracted, suppressed, dismissed) was handled at `actedAt` if
  set, otherwise `updatedAt`. Pending, shown and snoozed are open.
- **Rationale:** Dev 3's model has no separate "handled at" field; `updatedAt` is set when the status
  changes.

## R3. Timed schedules only look at the latest occurrence
- **Decision:** for daily and weekly reminders, the candidate is the most recent occurrence at or before
  `now` that is after the last handled one; if there is none, the next occurrence after `now` (not due).
- **Rationale:** after days offline only one occurrence is judged (US4 scenario 4), so the caller never
  loops through old ones.

## R4. Pause window
- **Decision:** `[bedtime, 06:00)` on the clock, wrapping past midnight when bedtime ≥ 06:00. An interval
  due time inside it moves to the next 06:00.
- **Rationale:** D21, with 06:00 from D18.

## R5. Times
- **Decision:** local `DateTime` values, built with the `DateTime(y, m, d, h, min)` constructor so
  daylight-saving days still land on the right clock time.
