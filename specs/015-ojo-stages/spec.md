# Spec 015: OJO's stages (spots, sneaky peeks, walk-bys)

**Status:** experimental, on top of spec 014 (same "WIJIT exp" build). Owner: Dev 3 (also Dev 1's side).
Previews approved by the user 2026-12-09 (walk-by, run, trip, edge / top / bottom spots) plus a
sneaky hide-and-seek peek the user asked for.

## Why
OJO always peeks from the same bottom corner. Variety makes him feel alive: he leans in from the side,
hangs upside down from the top, pops up from the bottom, plays hide-and-seek, or waddles / runs /
trips across the bottom of the screen.

## Stages (the request's `stage`)
| Stage | Window (dp) | Where | Taps | What happens |
|---|---|---|---|---|
| `corner` / null | 272 × 204 | bottom, user's side | yes | today's peek, unchanged |
| `edge` | 240 × 236 | side edge, centre −60 | yes | lies along the side edge, feet off screen, head and near arm come around the edge (≈ −80° tilt), bubble above him inside the window |
| `top` | 272 × 232 | top (below status bar), user's side | yes | hangs upside down from the top edge, head and arms below, gentle sway; bubble beside him toward the centre, lower in the window |
| `bottom` | 272 × 204 | bottom centre | yes | pops up like a gopher (≈ 75 % of him), squash on landing; bubble above |
| `sneak` | as corner, moves | see below | yes | hide-and-seek, then a normal peek |
| `walk` | full width × 236 | bottom | **no** | waddles in, stops mid-screen, waves and talks, waddles out the other side |
| `run` | full width × 236 | bottom | **no** | dashes across leaning in, arms pumping, dust puffs, bubble rides along |
| `trip` | full width × 236 | bottom | **no** | walks in, stumbles, flat on the floor with dizzy stars, gets up with a sad pout, "Oops! I'm okay! 😅" in his bubble before his line, walks out |

Native (`OverlayGeometry.layoutFor`, done) places the window. Walk-bys use `FLAG_NOT_TOUCHABLE`, so
they show **no button**; the window still leaves at the normal retract time (8–12 s) and that end is
reported as ignored (fine for chats; chats are never retried).

**Sneak.** The overlay engine runs it and calls the overlay channel method
`moveTo({'stage': <corner|edge|top|bottom>, 'corner': <bottomLeft|bottomRight>})` to move its window
between hops (native only moves the window). Sequence (≈ 3.4 s before the bubble): at the *opposite*
bottom corner he slowly peeks (only ears and eyes, 1.2 s), ducks (0.4 s); move to the `edge` on the
user's side: peeks (eyes only, 1.0 s), ducks (0.4 s); move to the user's corner: comes in fully with a
cheeky face and his line, and the normal corner peek runs for the time left. Taps work in every hop
(a tap during the hide-and-seek just jumps to the final peek).

**Timing.** Every stage fits inside the retract time the request carries (8–12 s): fixed enter / exit
parts, and the talking part gets the rest. Walk-by: in 2.0 s, out 2.0 s. Run: crosses in ~2.6 s,
bubble rides along, then he is gone (the window may sit empty until the retract). Trip: in 1.4 s,
stumble + floor + up 2.5 s, out 1.8 s. A joke in a walk-by shows its punchline by itself halfway
through the talking part. Reduce motion: every stage just fades in place.

## Motion (puppet)
Front-facing waddle from the existing rig (separate left / right legs and arms): legs swing ±8° and lift
alternately, arms swing, whole figure sways ±4° around the feet and bobs; run = faster (period ~0.28 s
vs 0.55 s), bigger amplitudes, 10° lean into the direction, happy face, dust puffs at each step.
Facing the camera is fine (approved). The preview script is
`scratchpad/motion/render.py` (reference only, not shipped).

## Who picks the stage (domain)
`SpotsMode` setting (`ui_prefs.json` key `spots`: `corner` | `mix`, default `mix`).
- Corner only → always `corner`.
- Reminders (not chats): retry, welcome-back and night (21:00–06:00) → `corner`. Otherwise weights:
  corner 35, edge 20, top 15, bottom 15, sneak 15.
- Chats: jokes with a punchline need taps → corner 25, edge 25, top 15, bottom 15, sneak 20.
  Other chats → walk 38, run 12, trip 5, corner 10, edge 12, top 8, bottom 8, sneak 7.
- (D43, 2026-12-12: raised from corner 55 / 40 / 25 after a day-long test showed OJO
  almost always in the corner.)
- No two `trip`s within 2 hours (keep it a surprise); fallback `walk`.

## Settings (OJO & peek)
- "Peek spots": Corner only / Mix it up (saved as `spots`).
- "Try a move" chips: Edge · Top · Bottom · Sneaky · Walk · Run · Trip — each shows that stage now with
  a fitting chat line (through the real overlay, like Try a chat).

## Rules
- AC1 Old requests (no `stage`) look and behave exactly as today.
- AC2 Only walk-bys are untouchable; every other window stays small and non-focusable.
- AC3 Nothing stays longer than the retract time (≤ 12 s).
- AC4 Corner-only mode never sends another stage.
- AC5 Reduce motion: no walking, hopping or swaying; a fade in the stage's spot.
