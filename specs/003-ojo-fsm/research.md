# Research: spec 003

Design choices for the code. Behaviour decisions are Dev 2's and live in
`docs/roles/dev2-notes.md` (D1–D18); this file only covers *how* they are built.

## R1. Suppression policy is a plain function
- **Decision:** `SuppressionReason? suppressionReason({snapshot, priority, quietApps})`; `null` means
  show.
- **Rationale:** no state, so a test table can cover every case (SC-001). Reuses Dev 3's
  `SuppressionReason` enum, the same values the queue stores.
- **Alternatives:** a class with a `decide` method (no benefit without state); a new domain enum
  (duplicates Dev 3's).

## R2. The state machine returns effects instead of calling the gate
- **Decision:** each input method returns a `List<OjoEffect>` (show bubble, hold, drop, acted,
  snoozed, retracted, scheduleCheck). The caller performs them.
- **Rationale:** the machine needs no fakes of I/O and no `async`; tests check state + effects
  synchronously with `FakeClock` (FR-012). The I/O wiring (gate, repositories) lives in the
  `OjoBrain` that specs 002/006 add and Dev 1 runs from `backgroundMain`.
- **Alternatives:** the machine calls `ContextGate.showOverlay` itself (simpler to call, but every
  test needs async fakes, and D16's failure path is harder to drive).

## R3. Time handling
- **Decision:** the machine stores deadlines (`snoozeUntil`, `bubbleDeadline`) computed from
  `clock.now()`. A `check()` input, called by the caller's timer (every 60 s, D10, or sooner), acts on
  any deadline that has passed.
- **Rationale:** no `Timer` in the domain, so tests just `advance` the `FakeClock` and call
  `check()`.
- Safety timeout (FR-011) = `retractSeconds` + 5 s.

## R4. Reasons for holds that are not phone facts
- **Decision:** a hold effect carries `SuppressionReason? reason`. `null` means OJO held it for its
  own cause (overlay failed, D16; OJO busy, D17); the effect also names that cause in a small
  `HoldCause` enum.
- **Rationale:** Dev 3's enum has no value for these yet. Spec 006 decides how to store them (or asks
  Dev 3 to add a value). No change to `lib/data/` from this spec.

## R5. Same-type check for D17
- **Decision:** "same type" compares `ReminderKind`; for `custom` it also compares the reminder id,
  so two different custom reminders count as different types.
- **Rationale:** two custom reminders are unrelated to each other, so dropping one for the other
  would lose a user's reminder. (Flag for Dev 2 at review.)

## R6. Dialogue randomness
- **Decision:** `OjoDialogue(Random random)`; it remembers the last line index per kind and re-picks
  from the remaining lines, so a line never repeats twice in a row (FR-015).
- **Rationale:** `Random(seed)` makes tests deterministic (constitution II).

## R7. Poses as string keys
- **Decision:** use the existing keys `'peek'`, `'sleepy'`, `'happy'` as strings; a test checks each
  key used is in `ojoPoses` (`lib/overlay/ojo_poses.dart`, a pure-Dart constant).
- **Rationale:** no new type, and the existing pose test keeps art and keys in sync.

## R8. Settings already hold a DND flag
- **Note:** Dev 3's `AppSettings` has `hardRemindersBypassDnd`. D9 says hard reminders always bypass
  DND, and they never enter this machine, so spec 003 ignores the flag; spec 002 records it.
