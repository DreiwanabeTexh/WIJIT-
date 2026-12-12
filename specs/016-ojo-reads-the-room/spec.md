# Spec 016: OJO reads the room (experimental build)

**Status:** built on `feat/015-ojo-stages` (experimental). **Owner:** Dev 3, for Dev 2 to review (D44, D45).

## Why
A day-long test on a real phone found three nudges that felt wrong:
- a neck or posture stretch while the user was already lying down;
- a stretch right before sleeping;
- water right before sleeping.

## What
1. **Wind-down (D44).** Water and stretch pause from 60 minutes before the bedtime reminder's
   time until 06:00, not only from bedtime (D21). Bedtime and screen time are unchanged.
2. **Lying down (D45).** Each check reads one gravity sample.
   - **Native side:** `GravityProbe` registers, takes the first reading, unregisters, and gives up
     after 400 ms. It reports the facts `gravity: [x, y, z]` (m/s²) and `displayRotation: 0..3`.
   - **Dart side:** `postureOf()` (in `lib/domain/posture.dart`) decides the posture:
     - a reading far from 1 g means unknown;
     - a screen facing the floor means lying on the back;
     - the phone on its side while the app stays in portrait means lying on the side;
     - anything else means upright.
   - **Effect:** while lying down, stretch nudges use `OjoDialogue.lyingLines` (moves you can do in
     bed). Minimal tone stays minimal. Unknown means no change.

## Acceptance (all covered by tests)
- **AC1.** With a 23:00 bedtime, water due at 22:30 waits until 06:00, and water due at 21:59 shows.
  (`reminder_scheduler_test.dart`)
- **AC2.** `ContextSnapshot` reads, round-trips, and nulls out malformed `gravity` and
  `displayRotation`. (`context_snapshot_test.dart`)
- **AC3.** `postureOf` gives (`posture_test.dart`):
  - lying for "on the back" and for "on the side with the app in portrait";
  - upright for "sitting", "looking into the lap" and "sideways with landscape";
  - unknown for no reading or a shaky reading.
- **AC4.** Lying down, a stretch (including a welcome back) uses the lying lines, water is
  unchanged, and minimal stays minimal. (`ojo_dialogue_test.dart`, `ojo_brain_test.dart`)

## Privacy
The reading is used in memory for one check and never stored or sent. Sensors need no permission.
