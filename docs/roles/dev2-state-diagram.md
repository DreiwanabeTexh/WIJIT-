# OJO state diagram (Dev 2, checkpoint 1)

This is how OJO decides, for **soft** nudges (water, stretch, bedtime, screen time, and custom
reminders marked soft). Hard reminders (alarm, med, event, timer) never enter this machine: they ring
natively and bypass games and DND (decision D9). The decisions Dx are in [`dev2-notes.md`](dev2-notes.md).

Spec 003 turns this into pure Dart in `lib/domain/`. All time comes from the injected `Clock`.

## States
| State | Meaning |
|---|---|
| `idle` | Nothing on screen; waiting for a due nudge or a re-check. |
| `suppressed` | The policy said "busy"; the nudge went to the deferred queue (screen time is dropped instead, D7). |
| `peeking` | `showOverlay` was called; waiting for it to complete. If it fails, the nudge is queued like a suppressed one (D16). |
| `awaitingResponse` | The bubble is on screen; waiting for the one event: tap or retract. |
| `acted` | Tap on a "done" pill (water, stretch, soft custom) (D13). |
| `snoozed` | Tap on an "In a bit" pill (bedtime, screen time), **or** the first ignore (D13, D14). It peeks again after `defaultSnoozeMinutes`. |
| `retracted` | Ignored a second time; give up until the next due time (D14). |

## Inputs
- **due nudge**: from the scheduler (spec 002).
- **policy result**: `SuppressionPolicy(snapshot, reminder, quietApps)` → allow, or suppress with a reason.
- **overlay result**: the `showOverlay` future completes (the bubble is up), then exactly one `OverlayEvent`: `actionTapped` or `retracted`.
- **clock tick**: the snooze time has passed; the 60 s re-check while the queue is not empty (D10).

## Diagram
```mermaid
stateDiagram-v2
    [*] --> idle

    idle --> peeking: due nudge AND policy allows / showOverlay
    idle --> suppressed: due nudge AND policy says busy
    suppressed --> idle: enqueue (expiry per kind, D7), screen time dropped

    idle --> peeking: 60 s re-check, phone free AND queue has a winner (D8, D12) / welcome-back line

    peeking --> awaitingResponse: showOverlay completed
    peeking --> suppressed: showOverlay failed (D16)
    awaitingResponse --> acted: tap on "done" pill
    awaitingResponse --> snoozed: tap on "In a bit" pill
    awaitingResponse --> snoozed: retracted (1st ignore)
    awaitingResponse --> retracted: retracted (already retried)

    snoozed --> peeking: snooze time passed AND policy allows
    snoozed --> suppressed: snooze time passed AND policy says busy

    acted --> idle
    retracted --> idle
```

**Not drawn, to keep the diagram readable:**
- While OJO is handling a nudge (`peeking`, `awaitingResponse` or `snoozed`), a newly due nudge does
  not change the state: the same type is dropped, a different type is held (D17). Screen time is
  never held (D7): the brain only offers it when the phone and OJO are free (D30), a snoozed one waits
  while busy, and a lock and unlock forgets it.
- If the overlay never reports a tap or retract, OJO treats the bubble as ignored after the retract
  time plus 5 s (spec 003 FR-011).
- `acted`, `retracted` and `suppressed` are passed through on the way back to `idle`.

## Suppression policy (summary)
A soft nudge is **suppressed** if any of these is true: `isGameLikely`, `isFullscreenLandscapeVideo`,
`isInCall`, `isDnd`, or `foregroundPackage` is in Quiet Apps (D4).
Unknown (`null`) facts (D3): game or video unknown → **allow**; call or DND unknown → **suppress**;
foreground package unknown → the Quiet Apps check does not match.

## Pose keys (proposal for Assets 2, uses the six existing pictures, no new art)
| Pose key | When |
|---|---|
| `peek` | a daytime nudge bubble (the default) |
| `sleepy` | a bedtime nudge, or any soft nudge from 21:00 (D5, D15) |
| `happy` | the welcome-back nudge after the queue (D8), and the hub after an `acted` |
| `talk` | OJO speaking inside the app (hub) |
| `shh` | the hub's deferred list: "OJO kept quiet while you were busy" (D11) |
| `idle` | the hub at rest |

The pose keys stay exactly `idle, peek, talk, happy, sleepy, shh` (`lib/overlay/ojo_poses.dart`), so the
pose test and the art do not change.
