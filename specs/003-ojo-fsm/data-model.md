# Data model: spec 003 (in memory only)

Nothing here is stored. Spec 006 stores held nudges.

## OjoNudge (input)
| Field | Type | Notes |
|---|---|---|
| reminderId | int | from Dev 3's `Reminder.id` |
| kind | `ReminderKind` | soft kinds only: water, stretch, bedtime, screenTime, custom |
| title | String | used as the line for custom (FR-018) |
| welcomeBack | bool | true when it comes from the queue (D8): `happy` pose + welcome-back line |

## OjoState
`idle`, `peeking`, `awaitingResponse`, `acted`, `snoozed`, `retracted`, `suppressed`.
`acted`, `retracted` and `suppressed` are passed through on the way back to `idle`; the effects
record that they happened, so the caller can update the reminder instance status.

Machine memory while handling a nudge: `current` (OjoNudge?), `ignoredOnce` (bool),
`snoozeUntil` (DateTime?), `bubbleDeadline` (DateTime?).

## Inputs → transitions
| Input | From | To | Effects |
|---|---|---|---|
| `nudgeDue(n, reason)` reason null | idle | peeking | ShowBubble |
| `nudgeDue(n, reason)` reason set | idle | idle (via suppressed) | Hold(reason), or Drop if screenTime |
| `nudgeDue(n, _)` while busy | peeking / awaiting / snoozed | unchanged | Drop if same type, else Hold(ojoBusy) (D17) |
| `overlayShown()` | peeking | awaitingResponse | — (sets bubbleDeadline) |
| `overlayFailed()` | peeking | idle (via suppressed) | Hold(overlayUnavailable) (D16) |
| `tapped()` done kinds | awaitingResponse | idle (via acted) | Acted |
| `tapped()` bedtime / screenTime | awaitingResponse | snoozed | Snoozed |
| `retracted()` first ignore | awaitingResponse | snoozed | Snoozed |
| `retracted()` already ignored | awaitingResponse | idle (via retracted) | Retracted |
| `check()` after bubbleDeadline | awaitingResponse | as `retracted()` | as `retracted()` |
| `check(reason)` after snoozeUntil, reason null | snoozed | peeking | ShowBubble |
| `check(reason)` after snoozeUntil, reason set | snoozed | idle (via suppressed) | Hold(reason) / Drop if screenTime |
| a tap or retract when not awaiting | any | unchanged | none (ignored) |

## Effects
`ShowBubble(nudge)` (the caller builds the `OverlayRequest` with the dialogue, so the machine does not depend on it), `HoldNudge(nudge, SuppressionReason? reason, HoldCause cause)`,
`DropNudge(nudge)`, `NudgeActed(nudge)`, `NudgeSnoozed(nudge, until)`, `NudgeRetracted(nudge)`.
`HoldCause`: `busyPhone`, `overlayUnavailable`, `ojoBusy`.

## Bubble (from the dialogue)
| Field | Rule |
|---|---|
| text | from the kind's day / night / welcome-back pool; custom = its title |
| pose | `happy` if welcome back; else `sleepy` if bedtime or night (21:00 ≤ t or t < 06:00); else `peek` |
| actionLabel | "done" label for water, stretch, custom; "In a bit" for bedtime, screenTime |
| corner | from settings `overlayCorner` |
