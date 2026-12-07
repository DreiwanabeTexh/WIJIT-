# Research: spec 006

## R1. "Passed over" nudges stay listed but do not peek (D11)
- **Decision:** the brain remembers when it last resurfaced a nudge; only entries queued after that can
  resurface. The passed-over ones stay `queued` (so the hub lists them) until they expire.
- **Rationale:** no schema change. After an app restart the memory is empty, so at most one passed-over
  nudge may peek once more, still within its expiry; acceptable.

## R2. The waiting line keeps the instance pending
- **Decision:** a nudge in the waiting line keeps its instance `pending`, so the scheduler does not
  create a second one (open instance, spec 002 FR-003).
- **Orphans:** an open instance the brain does not know (left by a previous run) is closed as
  `dismissed` on the next tick, which also re-anchors interval reminders (D20).

## R3. One snapshot per tick
- **Decision:** `tick()` asks the gate once and uses that answer for every decision in the tick.
- **Rationale:** fewer native calls (battery) and consistent decisions within a tick.

## R4. Failed overlay
- **Decision:** `showOverlay` throwing counts as failed (D16); the nudge waits in line (D24) and is
  offered at the next tick, not in the same one, to avoid a tight retry loop.

## R5. Ranking table
- water 0, stretch 1, bedtime 2, custom 3 (D12, custom last as agreed in D12's note); ties: newest
  `queuedAt` first, then highest id.
