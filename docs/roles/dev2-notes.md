# Dev 2: decision log

The ideas and behaviour decisions in this file are Dev 2's. The AI offered the options; Dev 2 chose.
Each entry gives the decision, the options considered, and why.

## Checkpoint 1: idea pass (2026-12-07)

### D1. OJO's personality: cheerful buddy
- **Options:** shy, curious peeker · cheerful buddy · calm caretaker.
- **Chosen:** cheerful buddy. OJO is upbeat and encouraging, like a friend cheering you on.
- **Why:** it is easy to like and suits wellness nudges. The known risk is that it can feel loud at
  night or when the user is tired; how bedtime lines handle that is still open (see open questions).

### D2. Line style: a small rotating pool
- **Options:** one short question per kind · one short statement per kind · a small pool per kind.
- **Chosen:** two or three short lines per reminder kind, rotated so the same line is not shown twice
  in a row.
- **Why:** OJO feels more alive when it does not repeat itself. Rotation uses injected, seedable
  randomness (constitution II), so tests can predict which line is picked.

### D3. What a `null` (unknown) fact means: decided per fact
- **Options:** unknown = stay quiet · unknown = speak · decide per fact.
- **Chosen:** per fact.
  - `isGameLikely` or `isFullscreenLandscapeVideo` unknown → **speak** (treat as not busy).
  - `isInCall` or `isDnd` unknown → **stay quiet** (suppress and queue).
  - `foregroundPackage` unknown → the Quiet Apps check cannot match, so it does not suppress.
- **Why:** game and video facts are null whenever usage access is off, which is common. If unknown
  meant quiet, OJO would never speak for those users. An unknown call or DND is rare, and
  interrupting a call is the worst case, so OJO stays quiet then.

### D4. Quiet Apps: treated the same as a game
- **Options:** suppress and queue (same as a game) · suppress and drop.
- **Chosen:** suppress and queue. Held nudges show after the user leaves the app.
- **Why:** it is one rule for every "busy" reason, which is simpler to test and to explain.

### D5. Night tone: softer at bedtime
- **Options:** softer at bedtime · always cheerful.
- **Chosen:** bedtime wind-down lines, and any soft nudge late at night, use calmer words and the
  `sleepy` pose. OJO stays friendly, just quieter.
- **Why:** a loud, cheerful line at bedtime works against the point of a wind-down nudge. "Is it
  night" is read from the injected Clock. **Night starts at 21:00** (D15).

### D6. Screen time: continuous minutes
- **Options:** continuous minutes of use · daily total.
- **Chosen:** the number is minutes of unbroken phone use (for example 45). When it is reached, OJO
  suggests a break.
- **Why:** the user can act on it right now, and it matches the PRD's "doomscrolling" idea. A daily
  total often arrives too late to change anything.
- **Dependency:** `ContextSnapshot` has no "screen on / unlocked since" fact today. **Ask Dev 1** for
  one (it is a fact, so it belongs on the native side). Tell **Dev 3** that the stored number means
  continuous minutes.

### D7. Queue expiry: per reminder kind
- **Options:** per kind · a fixed 2 hours · never expire.
- **Chosen:** decided per kind.
  - Water and stretch expire at the reminder's next due time, because a fresh one replaces them.
  - Bedtime expires about 2 hours after it was due.
  - Screen time is not queued at all (it expires at once), because it only matters while the user
    is still on the phone.
- **Why:** no stale "stretch!" right after a fresh one, and no pile-up after a long game.

### D8. Several held nudges: only the newest is shown
- **Options:** one combined bubble · one at a time · only the newest.
- **Chosen:** when the phone becomes free, OJO shows one held nudge, the newest, and dismisses the
  rest.
- **Why:** it is the quietest option. The user comes back from a game to one friendly peek, not a
  burst of them.
- **Refined by D11 and D12:** "newest" means the most important first, and the others are not
  peeked but stay listed in the hub until they expire.

### D9. Soft vs hard: fixed by kind, custom reminders choose
- **Options:** fixed by kind, with custom reminders choosing · events soft · hard reminders respect DND.
- **Chosen:**
  - **Soft** (OJO nudge, suppressed and queued): water, stretch, bedtime, screen time.
  - **Hard** (always delivered): alarm, med, event, timer.
  - **Custom:** uses the `priority` the user picked (the field already exists in Dev 3's model).
  - Hard reminders **bypass DND**.
- **Why:** this matches what is already built. Alarms and meds ring natively through games and DND,
  so no ADR is needed. Record it in spec 002.

### D10. Re-check interval: every 60 s
- **Options:** 60 s · 30 s.
- **Chosen:** while the queue holds something, check `gate.snapshot()` every 60 s. No timer runs
  when the queue is empty. Also check once when the app opens.
- **Why:** this is the lowest battery cost, and a held nudge arrives at most about 1 min late.

### D11. Held nudges that are not peeked stay listed in the hub
- **Options:** visible until expired · gone.
- **Chosen:** only one held nudge peeks (D8), but the others stay in the hub's deferred list
  ("you missed: …") until they expire (D7).
- **Why:** it keeps the PRD's "view deferred reminders" feature. Spec 006 has to make sure a nudge
  that stays listed but was passed over does not peek on the next 60 s check.

### D12. Which held nudge wins: water > stretch > bedtime
- **Options:** most important first · strictly newest. Dev 2 set the order.
- **Chosen:** water first, then stretch, then bedtime; the newest wins within the same kind. Screen
  time is never queued (D7). A soft custom reminder ranks last (AI default, to confirm in spec 006).
- **Why:** this is Dev 2's own ranking. Water is the most frequent and the easiest to act on right
  after a game, and bedtime is the least time-critical once it has been missed.

### D13. The action pill depends on the kind
- **Options:** always "Done" (acted) · always "In a bit" (snooze) · per kind.
- **Chosen:**
  - Water and stretch: the pill is a "done" action (for example "On it!"). A tap means **acted**.
  - Bedtime and screen time: the pill is "In a bit". A tap means **snoozed** for
    `defaultSnoozeMinutes`.
  - A soft custom reminder gets the "done" pill (AI default, to confirm in spec 003).
- **Why:** you can drink water right away, but you cannot instantly finish winding down or put the
  phone away, so a "done" button would be dishonest there.

### D14. An ignored bubble gets one gentle retry
- **Options:** one retry · let it go.
- **Chosen:** if the bubble retracts by itself (8–12 s, no tap), OJO peeks again once after
  `defaultSnoozeMinutes`. If that one is ignored too, the nudge is marked **retracted** and OJO waits
  for the next due time.
- **Why:** a single missed glance should not lose the nudge, and stopping after one retry keeps OJO
  from nagging.

### D15. Night starts at 21:00
- **Options:** the AI proposed 22:00; Dev 2 chose 21:00.
- **Chosen:** from 21:00 OJO uses the calmer night lines and the `sleepy` pose (D5). The night ends at
  06:00 (D18).
- **Why:** it is Dev 2's choice: wind-down should start early enough to matter.

### D16. If the bubble cannot be shown, queue the nudge
- **Options:** queue it as if the phone were busy · drop it.
- **Chosen:** if `showOverlay` fails (for example, the overlay permission was turned off), the nudge
  is treated like a suppressed one and goes to the deferred queue.
- **Why:** the nudge is not lost, and it can still be seen in the hub's deferred list.

## Spec 003 clarifications (2026-12-07)

### D17. A nudge due while OJO is busy: hold it only if it is a different type
- **Options:** always hold it · always drop it · hold only a different type.
- **Chosen:** while a bubble is up or OJO is snoozed, a newly due nudge of the **same** type is
  dropped and one of a **different** type is held in the queue.
- **Why:** no duplicate "water!" nudges, and nothing of another kind is lost.

### D18. Night ends at 06:00
- **Options:** 06:00 · 07:00 · 08:00.
- **Chosen:** night is from 21:00 until 06:00; at 06:00 OJO is cheerful again.
- **Why:** early risers get the cheerful OJO straight away.

## Checkpoint 4: OJO's lines (2026-12-08)

### D19. The lines are Dev 2's own, in Taglish with emoji
- **Options:** keep the AI's English draft · edit it.
- **Chosen:** Dev 2 rewrote many lines: a mix of English and Tagalog, playful references and emoji
  (for example "Sleepy yet? Tulog na tayo bes. 😴"). The full list is in
  [`dev2-ojo-lines.md`](dev2-ojo-lines.md).
- **Why:** it makes OJO sound like a real friend to the users the app is built for, which fits the
  cheerful-buddy personality (D1).

## Checkpoint 5: reminder scheduler, spec 002 (2026-12-08)

### D20. Interval reminders count from when the last one was handled
- **Options:** from the last handled nudge · a fixed clock grid.
- **Chosen:** water (60 min) and stretch (45 min) are next due one interval after the last nudge was
  handled: done, given up on, dropped, or held. Drinking at 10:20 means the next water is at 11:20.
- **Why:** it follows the user's real rhythm, and nudges never pile up after a late tap.

### D21. Interval nudges pause after bedtime
- **Options:** pause at night (21:00–06:00) · pause after bedtime · run all night.
- **Chosen:** interval nudges (water, stretch) do not fire from the bedtime reminder's set time (for
  example 23:00) until 06:00. If the bedtime reminder is off or missing, there is no pause. Bedtime
  and timed custom reminders still fire at their own time.
- **Why:** it follows each user's own bedtime instead of a fixed hour.

### D22. Missed nudges are caught up only if still fresh
- **Options:** catch up if fresh · always skip · always catch up one.
- **Chosen:** a nudge missed because the phone was off or OJO was not running is treated like a held
  one: shown once if it is still within its expiry (D7), skipped otherwise.
- **Why:** it reuses the expiry rule Dev 2 already chose, so there is one idea of "too old".

### D23. Timed custom reminders expire after 2 hours
- **Options:** the AI's default (2 h, like bedtime) · something else.
- **Chosen:** confirmed by Dev 2: daily, weekly and one-off soft custom reminders go stale 2 h after
  their time. Interval custom reminders expire at their next due time, like water.
- **Why:** one rule for every reminder with a set time.

## Checkpoint 6: deferred queue, spec 006 (2026-12-08)

### D24. Nudges OJO holds for its own reasons wait in line, not in the queue
- **Options:** wait in line (in memory) · ask Dev 3 and Assets 1 for new reasons · wait now, reasons later.
- **Chosen:** a nudge held because OJO was busy with another bubble (D17) or because the bubble could
  not be shown (D16) is **not** stored in the deferred queue. OJO keeps it in memory and offers it as
  soon as it is free (or on the next check, if the overlay failed). It is not listed in the hub, and an
  app restart forgets it.
- **Why:** no other role has to change anything, and the scheduler creates the next one anyway. Only
  nudges held because the **phone** was busy go to the stored queue.

### D25. The welcome-back nudge waits for two free checks in a row
- **Options:** two free checks in a row · the first free check · after 5 minutes free.
- **Chosen:** after a game, call, video, DND or Quiet App, OJO shows the welcome-back nudge only when
  two checks in a row (about 1–2 min) both say the phone is free.
- **Why:** it avoids popping up on a short loading screen between two matches, and is still quick.

## Task A: the user's settings (2026-12-08)

### D26. Tones: your lines are cheerful, chill reuses them, minimal gets a short pool
- **Options:** new chill and minimal pools · minimal as one fixed line · cheerful and chill share your lines, only minimal is new.
- **Chosen:** *cheerful* = Dev 2's lines (D19), unchanged. *chill* = Dev 2's lines too (see D27).
  *minimal* = a new pool of very short lines (AI draft in `dev2-ojo-lines.md`, Dev 2 to edit), used by day,
  at night and for welcome back.
- **Why:** the least new writing; minimal is the only voice that really needs different words.

### D27. Chill uses the calm night lines all day
- **Options:** night lines all day · exactly like cheerful.
- **Chosen:** with the chill tone OJO always uses the night lines (and bedtime's calm lines), by day too.
  Welcome-back lines stay the same as cheerful.
- **Why:** chill then sounds calmer than cheerful without writing anything new.

### D28. The user's pose wins, except at night
- **Options:** the user always wins · the user wins by day · the user wins except at night.
- **Chosen:** if the user picked a pose for a reminder, OJO uses it, even for welcome back and bedtime by
  day. From 21:00 to 06:00 OJO is always `sleepy` (D5, D15, D18). With no pick, the pose table applies.
- **Why:** the user is in control, but OJO never looks hyper at night.

### D29. Button wording: keep the brain's
- **Options:** keep the brain's · use the app's previews · mix.
- **Chosen:** water "On it!", stretch "On it!", bedtime "In a bit", screen time "In a bit" (D13).
- **Why:** "In a bit" stays honest about the snooze length (the user's snooze setting, not always 5 min).
- **Hand-off to Dev 1:** the app's previews in `lib/ui/app/reminder_types.dart` should change water
  "Done" → "On it!", stretch "On it" → "On it!" and bedtime "5 more min" → "In a bit".

### D30. Screen time due while busy: wait, same session
- **Options:** wait for the next free check in the same session · drop it for the session.
- **Chosen:** no queue (D7). If the phone is busy (or OJO is showing another bubble) when screen time is
  due, OJO peeks at the next free check, as long as the phone has not been locked since. A lock and
  unlock ends the session, so the old nudge never shows. A snoozed screen-time nudge whose retry falls
  while busy also waits for a free check in the same session.
- **Why:** a long game is exactly when a break matters; locking the phone already is the break.

### D31. A held nudge waits for its active hours
- **Options:** skip it and keep it listed · dismiss it.
- **Chosen:** a held nudge never comes back outside its reminder's active hours. It stays in the queue
  and can come back once the window opens again, if it has not expired by then (D7). Another held nudge
  that is inside its hours may come back instead.
- **Why:** the user's hours always win, and nothing is thrown away early.

### D32. The user's "What OJO says" line is mixed into the pool
- **Options:** mix it into the pool · it always wins by day · it always wins (all tones, day and night).
- **Chosen:** in cheerful and chill, by day, the user's line (`Reminder.message`) joins that type's pool
  and rotates with OJO's lines (never twice in a row, D2). At night, for welcome back and in minimal,
  only OJO's pools are used. A custom reminder says its line, or its title when the line is blank, in
  every tone and at any time.
- **Why:** every reminder already has a line (the editor pre-fills the first preset, and the seeded
  reminders have one), so "the user's line wins" would hide OJO's lines almost all the time. Mixing it
  in means the pick is heard often and OJO still varies.

## OJO moves: timing, retry, poses and lines (2026-12-09)
Context: OJO now blinks, breathes, waves, talks and sleeps; he can hold a cup or a phone; the retract
slider (8–12 s) really works; the bubble fits about 2 short lines.

### D33. Timing: keep today's defaults
- **Options:** keep today's · snappier (8 s, retry 5 min, water 45, stretch 30) · calmer (12 s, retry
  15 min, water 90, stretch 60).
- **Chosen:** retract **10 s** (the middle of 8–12), retry after the user's snooze setting (**10 min**
  by default), water every **60 min**, stretch and screen time every **45 min**, bedtime at **23:00**.
- **Why:** already checked on the test phone, and a shorter retry would feel like nagging. The brain
  already uses whatever the user sets, so no code changed. (These defaults are Dev 3's, in
  `AppSettings` and the seeds.)

### D34. An ignored bubble's retry: same face, a "no rush" line
- **Options:** neutral face + "no rush" line · fully neutral · a mild "aw, okay" face · a sad face.
- **Chosen:** the one retry (D14) keeps the normal pose but says a line from a short **retry pool**
  ("Still here! No rush 💧"). The user's own line is not mixed in on the retry (D32), and minimal stays
  minimal. A re-peek after an "In a bit" tap is **not** a retry; it uses the normal lines.
- **Why:** WIJIT never guilt-trips. A sad face reads as blame, and it would also need a new overlay
  field (Dev 1). The line alone tells the user it is a second try.
- **Code:** `ShowBubble.retry` (state machine) → `bubbleFor(retry:)` → `OjoDialogue.retryLines`.

### D35. A pose and a prop for each reminder, matching the app
- **Options:** match the app · the same but no props at night · keep `peek`, add props only.
- **Chosen:**

  | Reminder | Pose by day | Prop |
  |---|---|---|
  | Water | `talk` | cup |
  | Screen time | `talk` | phone |
  | Stretch | `happy` (the wave) | none |
  | Bedtime | `sleepy` | none |
  | Custom | `peek` | none |
  | Welcome back | `happy` | the type's prop |

  From 21:00 to 06:00 OJO is `sleepy` (D5, D28) but **keeps** the cup or phone. A pose the user
  picked still wins by day (D28), and the prop stays with it.
- **Why:** the real overlay now looks like the app's previews. Before this, it always got `peek` with
  no prop.

### D36. Motion lines, and a 40-character cap
- **Options:** add motion lines + cap at 40 · replace the pools · cap only.
- **Chosen:** Dev 2's lines stay. New lines that match the motion were added (cup for water, phone for
  screen time, a wave for stretch, calm night ones), so a pool now has **2–4 lines** (was 2–3, D2). A
  test caps every line at **40 characters**, which is about 2 lines in the bubble. Two lines were over
  40 and were shortened (Dev 2 to check):
  - "Gonna be gonna be golden, gonna be stretchen! 😻" → "Gonna be golden, gonna be stretchen! 😻"
  - "Sabi ng lolo ko, tumingin ka muna sa malayo." → "Sabi ni lolo: tingin ka sa malayo."
- **Why:** the bubble cuts off longer lines, and a test stops anyone adding one again.
- The full list is in [`dev2-ojo-lines.md`](dev2-ojo-lines.md).

### D37. Home tap lines: Taglish, like the bubble
- **Options:** Taglish like D19 · plain English · keep today's and add one grumpy line.
- **Chosen:** new Taglish lines for the 6 tap reactions and 3 playful grumpy lines (5 quick pokes).
  They live in the UI, so they are a **hand-off to Dev 3** (list in `dev2-ojo-lines.md`, "Home tap lines").
- **Why:** the home screen and the peek should sound like the same OJO. The grumpy lines are teasing,
  never blaming.

## Experimental build: OJO chats (2026-12-09, for Dev 2 to review)

### D38. Chats between reminders (spec 014, proposed by Dev 3)
- **Proposed by Dev 3, not yet chosen by Dev 2.** Built in the experimental "WIJIT exp" build, which
  installs next to v1.0. Dev 2 can change any rule or line; the lines are in
  `lib/domain/ojo_chat_lines.dart` and the rules in `specs/014-ojo-companion/spec.md`.
- **What:** now and then, when the phone is free and OJO has nothing to do, he peeks in with a
  well-being check, a pep talk or short quote, a two-beat joke ("Why?" then the punchline), a witty
  one-liner, a movie-night line, or a screen-time fact ("1h 20m straight on screen! Eyes ok? 👀").
  Each kind has a pose and a small emote (heart, sparkles, star, laugh).
- **Rules:** a chat is never stored, queued, snoozed or retried; reminders always win; none for
  20 min after a reminder; about every 2 h (Sometimes, the default) or 45 min (Often), or Off; none
  from 22:00 to 07:00; minimal tone means no chats; no line repeats within 20 chats.
- **Why:** OJO felt like a timer that only talks about water. Chats make him a companion without
  adding pressure: no guilt, nothing to dismiss twice, nothing online.

### D39. Where OJO shows up (spec 015, proposed by Dev 3)
- **Proposed by Dev 3, not yet chosen by Dev 2.** Experimental build only.
- **What:** besides the corner, OJO can lean in from the side edge, hang upside down from the top, pop
  up from the bottom middle, play hide-and-seek (peeks at the other corner, then the edge, then comes
  in), or walk / run / trip across the bottom (chats only: the walk-by window lets taps through, so it
  has no button).
- **Rules:** setting "Peek spots": Corner only or Mix it up (default). Retries, welcome-backs and
  night peeks always use the corner. Weights are in `specs/015-ojo-stages/spec.md` and
  `lib/domain/ojo_stage.dart`; no two trips within 2 hours.

### D40. Batch 2 of lines; pools grow to 12
- **Chosen by Dev 2:** a second batch of lines (pop culture, OPM, Taglish jokes, new Home taps and
  pokes). Dev 3 cleaned up spelling and the 40-character cap and placed them; the list is in
  [`dev2-ojo-lines.md`](dev2-ojo-lines.md), "Batch 2".
- **Rule change:** a pool may now hold **2–12 lines** (was 2–4, D36). The 40-character cap stays.
- **Left out:** "Pax Silica ayaw, tubig din ayaw?" for Dev 2 to decide.

## Hand-offs from D33–D37 (2026-12-09)
- **Dev 3:** replace `_reactions` and `_pokedLines` in `lib/ui/screens/sanctuary_screen.dart` with the
  "Home tap lines" in `dev2-ojo-lines.md` (D37). Keep `OjoDialogue.dayLines[water].first` as the
  afternoon greeting; it did not change.
- **Dev 3:** no default changes (D33).
- **Dev 1 / Assets:** nothing needed. The overlay already reads `pose: 'talk'` and `prop: 'cup' | 'phone'`.
  A sad or "aw, okay" face on the retry was not chosen (D34), so `OverlayRequest` gets no face field.

## Agreements and hand-offs (checkpoint 1)
- **Assets 2** agreed the pose mapping in `dev2-state-diagram.md` (2026-12-07). The pose keys stay
  `idle, peek, talk, happy, sleepy, shh`.
- **Dev 1** will add a "screen on / unlocked since" fact for the screen-time nudge (D6) after Dev 2's
  part is done.
- **Dev 3** has been told that the screen-time number means continuous minutes (D6).
- **Dev 3** has been told (2026-12-08) that `AppSettings.hardRemindersBypassDnd` defaults to `false`
  but is unused, while hard reminders always bypass DND (D9).

## Fixes from the day-long device test (2026-12-12, for Dev 2 to review)
Numbered after D40 on the experimental branch.

### D41. A reminder with no saved hours keeps the 9 AM to 9 PM the app shows
- **Found:** water and stretch peeked after 21:00. The seeded reminders have no saved hours, the
  app showed 9:00 to 21:00 for them, but the brain read "no hours" as "no limit".
- **Now:** with no hours saved, a repeating reminder (water, stretch, screen time) uses
  `defaultActiveHours` (9:00 to 21:00), the same constant the app shows. A held one waits for
  them too (D31). A timed reminder (bedtime) keeps no limit, so bedtime still peeks at night.
- To get screen-time nudges at night, widen that reminder's hours in its editor.

### D42. Each line once before any repeats
- **Found:** lines felt repetitive. OJO only avoided the line it said last.
- **Now:** each type works like a shuffled deck: every line in its pool is said once before any
  line comes back, and the last line never opens the next round.

### D43. OJO shows up away from the corner more often (spec 015, experimental build)
- **Found:** in a day of use OJO walked by once and otherwise always peeked from the corner.
- **Now:** reminders corner 35, edge 20, top 15, bottom 15, sneak 15. Chats that need a tap
  corner 25, edge 25, top 15, bottom 15, sneak 20. Other chats walk 38, run 12, trip 5,
  corner 10, edge 12, top 8, bottom 8, sneak 7. Retries, welcome-backs and night stay in
  the corner, and "Peek spots: Corner only" still keeps him there.

### D44. Wind-down: water and stretch stop an hour before bedtime (experimental build)
- **Found:** water and stretch peeked while getting ready to sleep.
- **Now:** the D21 pause starts 60 minutes before the bedtime reminder's time (23:00 bedtime:
  22:00 to 06:00). Bedtime and screen time are not paused.

### D45. Lying down: stretch says moves you can do in bed (spec 016, experimental build)
- **Found:** "posture check" and neck lines while already lying down.
- **Now:** one gravity reading per check tells upright, lying down or unknown (`postureOf`).
  Lying down, stretch uses `lyingLines` (AI draft, 5 lines, Dev 2 to edit). Unknown changes nothing.

### D46. Christmas chats and the user's first name (spec 014, experimental build)
- **Christmas:** from Dec 16 (first Simbang Gabi) to Dec 25, about 35 % of chats come from
  `christmasLines` (8 lines, AI draft, Dev 2 to edit). They sparkle and the button says "Merry! 🎄".
- **Name:** with a profile name, about 20 % of other chats are `namedLines` check-ins with the
  first name (only if it is 12 letters or fewer). The name is read from the phone's own settings
  file and never leaves it.

### D47. Nightly recap (spec 014, experimental build)
- Once a day between 20:00 and 22:00, when OJO may chat (chats not off, tone not minimal, phone
  free), he sums up what was done since midnight: "Today: 6 sips, 3 stretches 💛".
- Nothing done means no recap: OJO never guilt-trips. The counts come from the stored
  reminder instances (`getActedSince`) and are only shown, never stored again.
- **Review fixes (2026-12-12):**
  - The recap waits for the 20-minute quiet after a reminder.
  - The recap keeps trying until 22:00 if nothing was done by 20:00.
  - D44: a morning bedtime (wind-down starting 06:00 to noon, someone who sleeps by day) pauses
    nothing. Before, a 07:00 bedtime paused water and stretch all day.
  - D45: lying down only changes the kinds that have lying lines (stretch).

### D48. Heads-up before events, meds and alarms (spec 017, experimental build)
- Events stored a "remind before" time that nothing used. Now OJO peeks once before:
  - an event, for its own lead (60 min by default);
  - an all-day event or birthday, "Today: …" from 9:00 to 21:00;
  - a med dose, 1 hour before, unless it was marked taken in the 2 hours before;
  - an alarm, 30 minutes before.
- It looks like a calm chat ("Got it!", talk pose, no walking), but it ignores the chat switch and
  the minimal tone, since it is information. A busy phone delays it until the thing starts.
- Chats keep the 20-minute quiet afterwards. Said once per occurrence, kept in memory only.
- It cuts in while a reminder only waits on its snooze (nothing on screen): the snoozed reminder
  is set aside and comes back with the same time left and its one retry. Found on the emulator:
  an ignored water or screen-time nudge otherwise held the heads-up for 10 minutes or more.
- **For Dev 2 to review:** the 1 h med and 30 min alarm leads, and whether a heads-up should also
  show when chats are off (chosen: yes).
