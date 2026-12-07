# Dev 2 guide: how OJO's brain behaves

A quick reference for Dev 2 (and for the final defense). It explains, in plain words, what OJO does in
every situation, based on the decisions in [`dev2-notes.md`](dev2-notes.md) (D1–D18). The diagram is in
[`dev2-state-diagram.md`](dev2-state-diagram.md). When code and this guide disagree, the tests win; fix
whichever one is wrong.

**Status key:** ✅ built and tested · 🔜 planned (later checkpoint)

## 1. All decisions on one page

| # | Topic | Decision | Built in |
|---|---|---|---|
| D1 | Personality | Cheerful buddy: upbeat, encouraging | dialogue ✅ |
| D2 | Lines | 2–3 short lines per type, never the same line twice in a row | dialogue ✅ |
| D3 | Unknown facts | Unknown game/video → speak; unknown call/DND → stay quiet; unknown app → not a Quiet App | policy ✅ |
| D4 | Quiet Apps | Same as a game: hold the nudge, show it later | policy ✅ |
| D5 | Night tone | Calmer words + `sleepy` pose at bedtime and at night | dialogue ✅ |
| D6 | Screen time | Minutes of continuous use since the last unlock, once per session | scheduler + brain ✅ |
| D7 | Expiry of held nudges | Water/stretch: at their next due time · bedtime: ~2 h · screen time: never held | queue ✅ |
| D8 | After being busy | Show only one held nudge, with a "welcome back" line and `happy` pose | brain ✅ |
| D9 | Soft vs hard | Soft: water, stretch, bedtime, screen time · hard: alarm, med, event, timer (bypass games and DND) · custom: user's choice | policy ✅ |
| D10 | Re-check | The brain is checked every 30–60 s by Dev 1's timer; the queue part only acts when something waits | brain ✅ (timer: Dev 1) |
| D11 | Hub list | Held nudges not shown as a peek stay listed in the app until they expire | brain ✅ |
| D12 | Which held nudge wins | water > stretch > bedtime > custom, newest first within a type | queue ✅ |
| D13 | The button | Water, stretch, custom: "done" (acted) · bedtime, screen time: "In a bit" (snooze) | state machine ✅ |
| D14 | Ignored bubble | One retry after the snooze time, then give up until next due time | state machine ✅ |
| D15 | Night starts | 21:00 | dialogue ✅ |
| D16 | Bubble can't be shown | Hold the nudge, like a busy phone | state machine ✅ |
| D17 | Nudge due while OJO is busy | Same type → dropped · different type → held | state machine ✅ |
| D18 | Night ends | 06:00 | dialogue ✅ |
| D19 | Lines | Dev 2's own lines, Taglish + emoji (`dev2-ojo-lines.md`) | dialogue ✅ |
| D20 | Interval rhythm | Water/stretch due one interval after the last one was handled (done, gave up, dropped or held) | scheduler ✅ |
| D21 | Night pause | Water/stretch pause from the bedtime reminder's time until 06:00; no bedtime reminder = no pause | scheduler ✅ |
| D22 | Missed (phone off) | Shown once if still fresh (D7 expiry), otherwise skipped | scheduler ✅ |
| D23 | Timed custom expiry | Daily, weekly and one-off custom reminders go stale 2 h after their time | scheduler + queue ✅ |
| D24 | OJO's own holds | Held because OJO was busy or the bubble failed → wait in line in memory, not stored, not in the hub | brain ✅ |
| D25 | Welcome-back timing | Only after two checks in a row find the phone free (~1–2 min) | brain ✅ |
| D26 | Tones | Cheerful = your lines · chill = your lines, calm · minimal = short pool (draft) | dialogue ✅ |
| D27 | Chill | The calm night lines all day; welcome back as cheerful | dialogue ✅ |
| D28 | User's pose | Wins by day (even welcome back, bedtime); a picked pose turns sleepy 21:00–06:00 | dialogue ✅ |
| D29 | Buttons | Water, stretch "On it!" · bedtime, screen time "In a bit" (app previews match) | dialogue ✅ |
| D30 | Screen time while busy | Not queued: waits for a free check in the same session; a lock and unlock ends it | brain ✅ |
| D31 | Held nudge outside its hours | Stays listed and waits; comes back only inside its hours, if not expired | brain ✅ |

Fixed rules (not choices): OJO shows **one bubble at a time**; a bubble leaves by itself after
**8–12 s**; if the phone never reports back, OJO counts the bubble as ignored after the retract time
**+ 5 s**.

## 2. "What happens if…"

Times assume the default settings: snooze 15 min, retract 10 s.

### The user and the bubble
| Situation | What OJO does |
|---|---|
| Water bubble, user taps **"On it!"** | Counts as done (`acted`). Bubble gone, OJO goes back to waiting. ✅ |
| Stretch or a custom reminder, user taps the button | Same as water: done. ✅ |
| Bedtime bubble, user taps **"In a bit"** | Snoozed: OJO peeks again in 15 min (if the phone is free then). ✅ |
| Screen-time bubble, user taps **"In a bit"** | Snoozed for 15 min, same as bedtime. ✅ |
| User **ignores** the bubble (first time) | It leaves by itself after 8–12 s. OJO tries **once more** in 15 min. ✅ |
| User ignores it **again** | OJO gives up (`retracted`) until that reminder is next due. ✅ |
| User tapped "In a bit", then ignores the re-peek | Still gets its one retry (retries count ignores, not peeks). ✅ |
| User taps **OJO's picture or the text** | Nothing: only the button counts (that is how the overlay is built). |
| User taps the button **twice** quickly | The second tap is ignored. ✅ |

### The phone is busy
| Situation | What OJO does |
|---|---|
| Water due during a **game** | Stays quiet; the nudge is held with reason "game". ✅ Shown after the game ✅ |
| Due during a **call**, **DND**, **fullscreen video** or a **Quiet App** | Same: held with that reason. ✅ |
| Several at once (e.g. game during a call) | Held; the stored reason is the most serious: call > DND > game > video > Quiet App. ✅ |
| **Screen-time** nudge due while busy | Not queued. Peeks at the next free check if the phone wasn't locked since; after a lock and unlock it's gone (D30). ✅ |
| Phone used 45 min without a lock (screen-time reminder set to 45) | One "phone break" bubble. Not again until the phone is locked and unlocked and another 45 min pass (D6). ✅ |
| Screen time snoozed, then the phone is locked | The snoozed one is forgotten; the count restarts at the unlock (D30). ✅ |
| Usage access is **off** (game unknown) | OJO still speaks, otherwise it would never speak for those users. ✅ |
| Call or DND **unknown** | OJO stays quiet (interrupting a call is the worst case). ✅ |
| **Alarm, med, event or timer** during a game or DND | Not OJO's job: they ring natively and always get through. ✅ |
| Snooze ends but the user is **now in a game** | The nudge is held instead of shown. ✅ |
| The **overlay permission** was turned off | Bubble can't be shown → nudge held, still visible in the app's list. ✅ |

### When nudges are due (seeded defaults: water 60 min, stretch 45 min, bedtime 23:00)
| Situation | What OJO does |
|---|---|
| User taps "On it!" for water at 10:20 | Next water is due at 11:20. ✅ |
| Water ignored twice (gave up) at 10:00 | Next water at 11:00. ✅ |
| Water held during a game at 10:00 | Counts as handled: next fresh water at 11:00 (the held one expires then). ✅ |
| A water nudge is still on screen or snoozed | No second water nudge is created. ✅ |
| Water would be due at 23:30, bedtime is 23:00 | Waits until 06:00. ✅ |
| User has no bedtime reminder (or turned it off) | Water and stretch continue all night. ✅ |
| Bedtime reminder at 23:00 | Due at 23:00 every day (never paused itself). ✅ |
| Custom reminder Mon & Wed 08:00 | Due at 08:00 on those days only. ✅ |
| One-off custom reminder at 15:00 | Due once at 15:00, never again. ✅ |
| Phone off at 23:00, back at 00:30 | Bedtime still shows (within 2 h). ✅ |
| Phone off at 23:00, back at 01:00 or later | Bedtime is skipped as missed. ✅ |
| Water was due 11:00, phone back at 12:00 | Skipped as missed; next water one interval from then. ✅ |
| Phone off for three days | Only the latest missed bedtime is judged, not all three. ✅ |
| An alarm, med, event or timer is due | Not the scheduler's job: rung natively, through games and DND. ✅ |

### After being busy (the deferred queue)
| Situation | What OJO does |
|---|---|
| Game ends | Check 1 free: nothing yet. Check 2 free: one welcome-back bubble (`happy`). ✅ |
| Game ends, but a new match starts a minute later | The free count starts over: no bubble during the loading screen. ✅ |
| Bedtime held at 23:00, phone busy until 01:30 | Expired at 01:00: removed, never shown. ✅ |
| Held nudge brought back, user ignores it | Same one-retry rule as any bubble. ✅ |
| Held nudges in the app's queue screen | Listed until they expire or come back. ✅ |
| Stretch due while the water bubble is up | Waits in line (not in the queue screen) and peeks right after water. ✅ |
| Overlay permission turned off | The nudge waits in line and is tried on every check until it works. ✅ |
| App was killed with a bubble open | On the next check the leftover is closed, and the rhythm continues. ✅ |

### Timing and overlaps
| Situation | What OJO does |
|---|---|
| A second **water** nudge is due while a water bubble is up or snoozed | Dropped (no duplicate water nudges). ✅ |
| A **stretch** nudge is due while water is up | Held for later; the water bubble is unaffected. ✅ |
| Two **different custom** reminders overlap | Treated as different: the second is held. ✅ |
| Game ends and water + stretch + bedtime are all held | One peek only: **water** (D12), "welcome back" line, `happy` pose; the others stay listed in the app until they expire. ✅ |
| A held water nudge waits past its next due time | Expires; the fresh one replaces it. ✅ |
| It's 21:30 and a water nudge shows | Calm night line + `sleepy` pose. ✅ |
| It's 06:00 | Cheerful daytime OJO again. ✅ |

### The user's settings (task A, D26–D28)
Read fresh on every check, so a change in the app works on the next check, no restart.

| Situation | What OJO does |
|---|---|
| **Gaming Gate off** | Never quiet for games, video, calls, DND or Quiet Apps: soft nudges always show. ✅ |
| One "Suppress when" switch off (for example calls) | That reason no longer holds a nudge; the others still do. ✅ |
| A reminder has **active hours** and it's outside them | Not due; it waits until the window opens. A window may pass midnight (22:00–06:00). ✅ |
| A held nudge's hours closed while the user was busy | It doesn't come back; it stays listed until its hours open again or it expires (D31). ✅ |
| Tone **cheerful** | Your lines, day and night as above (D19). ✅ |
| Tone **chill** | The calm night lines all day; welcome back as cheerful (D27). ✅ |
| Tone **minimal** | The short lines, day, night and welcome back (D26). ✅ |
| User picked a **pose** for a reminder | Used by day, even for welcome back and bedtime; from 21:00 to 06:00 OJO is `sleepy` (D28). ✅ |

## 3. Where each rule lives in the code

| File | What it is | Tests |
|---|---|---|
| `lib/domain/suppression_policy.dart` | One function: show, or hold with a reason (D3, D4, D9; the user's switches) | `test/domain/suppression_policy_test.dart` |
| `lib/domain/ojo_state_machine.dart` | OJO's states and what moves them (D13, D14, D16, D17) | `test/domain/ojo_state_machine_test.dart` |
| `lib/domain/ojo_dialogue.dart` | Lines, pose and button label (D1, D2, D5, D15, D18, D26–D28) | `test/domain/ojo_dialogue_test.dart` |
| `lib/domain/reminder_scheduler.dart` | When a soft reminder is due, not due, or missed (D7, D9, D20–D22; active hours) | `test/domain/reminder_scheduler_test.dart` |
| `lib/domain/deferred_queue_rules.dart` | How long a held nudge stays valid; which one comes back (D7, D11, D12, D23) | `test/domain/deferred_queue_rules_test.dart` |
| `lib/domain/ojo_brain.dart` | **The brain**: runs everything on each check and talks to the phone and the data (D8, D10, D24, D25) | `test/domain/ojo_brain_test.dart` |
| `lib/domain/clock.dart` | Where all time comes from (tests use a fake clock) | `test/domain/clock_test.dart` |

How the pieces fit: every 30–60 s Dev 1's timer calls the **brain**'s `tick()`. The brain asks the
phone for facts once → the **policy** says free or busy → the **scheduler** says which reminders are
due → the **state machine** decides what OJO does and returns instructions → the brain follows them:
show the bubble with the **dialogue's** line, store a held nudge in the queue (with its **queue rules**
expiry), or record the outcome. After two free checks the brain brings back the best held nudge. Only
the brain touches the phone and the data; everything else is plain rules, which is why every test runs
instantly.

Run the tests: `flutter test test/domain/`.
