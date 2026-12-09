# Spec 014: OJO companion chats (experimental build)

**Status:** experimental, after the v1.0 freeze (2026-12-09). If it is done and solid by the
defense (2026-12-11) it is presented; otherwise `v1.0` is presented and this stays a personal build.
**Owner:** Dev 3 (also covering Dev 1's native side). Lines drafted by Dev 3, Dev 2 to review (D38).

## Why
OJO only talks about water, stretching, screen time and bed. The team wants him to feel like a
companion: kind check-ins, pep talks, jokes, movie-night lines, a friendly screen-time fact, and
little bits of "magic" (a heart that pops out and vanishes). Everything stays on the phone: no
network, no LLM, no analytics.

## What the user sees
1. **Chats between reminders.** Every so often, when the phone is free and OJO has nothing else to
   do, he peeks in with a chat instead of a reminder: a well-being check, a motivational line or
   quote, a joke, a witty one-liner, a movie-night line, or a screen-time fact.
2. **Two-beat jokes.** The bubble asks ("Why did the phone wear glasses?") with a **"Why?"** button.
   Tapping it swaps the bubble to the punchline ("It lost its contacts! 😂") with a laugh emote and
   a **"Haha"** button; a second tap sends OJO off. If ignored, it just leaves at the normal time.
3. **Emotes.** A small emoji pops out beside OJO with a sparkle puff, floats up and fades away
   (about 1.6 s): a heart for check-ins, sparkles for pep talks, a star for movie lines, a laugh for
   punchlines and one-liners. On Home, some tap reactions pop a heart or sparkles too.
4. **Screen-time facts.** "1h 20m straight on screen! Eyes ok? 👀" (unbroken use, from the existing
   screen-on fact) or "3h 10m on screen today. Stretch? 📱" (today's total, a new on-device fact).
   OJO holds his phone prop. Never blaming.
5. **Settings > OJO & peek > OJO chats:** Off · Sometimes · Often, and a **Try a chat** button that
   shows a random chat through the real overlay right away (for demos).

## Rules (acceptance criteria)
- **AC1. Not a reminder.** A chat is never stored, queued, held, snoozed or retried. If the phone is
  busy, OJO is busy, or the overlay fails, the chat is simply dropped.
- **AC2. Reminders win.** A chat is only offered at the end of a check, after reminders were
  scheduled, when OJO is idle, nothing waits in line, and the phone was free for 2 checks in a row
  (as D25). After any real reminder bubble, no chat for 20 minutes.
- **AC3. Cadence.** Sometimes: about every 2 h; Often: about every 45 min; each gap jittered
  ±25 %, measured from the last chat (or from start-up). Off: never. No chats from 22:00 to 07:00.
  The default is Sometimes.
- **AC4. Variety.** No line repeats until at least 20 other chats were shown (or its pool ran out).
  Category weights follow the time of day:

  | Time | well-being | motivation | joke | one-liner | movie |
  |---|---|---|---|---|---|
  | 07:00–11:59 | 25 | 40 | 15 | 5 | 15 |
  | 12:00–17:59 | 20 | 15 | 30 | 15 | 20 |
  | 18:00–21:59 | 40 | 10 | 20 | 10 | 20 |

- **AC5. Screen-time facts.** Eligible when unbroken use ≥ 60 min, or today's total ≥ 3 h, and no
  fact was shown in the last 90 min. When eligible, a fact is picked 40 % of the time; unbroken use
  wins over today's total. Durations read "45m", "1h", "1h 20m". Without usage access there are no
  facts (other chats still work).
- **AC6. Looks.**

  | Kind | Pose | Prop | Emote | Button |
  |---|---|---|---|---|
  | well-being | happy (wave) | — | heart | "Thanks 💛" |
  | motivation | happy | — | sparkles | "Let's go!" |
  | joke (setup) | peek | — | — | "Why?" |
  | joke (punchline) | happy | — | laugh | "Haha" |
  | one-liner | talk | — | laugh | "Haha" |
  | movie | talk | — | star | "Nice!" |
  | screen fact | talk | phone | — | "Okay!" |

  The user's tone still applies: **minimal** turns chats off (it means "short and quiet", D26).
- **AC7. Lines.** All lines and punchlines are ≤ 40 characters (D36's cap), with `{t}` filled by the
  longest duration ("12h 59m").
- **AC8. Overlay stays safe.** The overlay is still non-focusable and gone by its normal retract
  time (8–12 s); the punchline reveal does not extend it. Old builds' requests without the new
  fields behave as before.
- **AC9. Privacy.** Today's screen-on total is computed on the phone from usage events, used only
  in memory, never stored or sent.
- **AC10. Side-by-side build.** `flutter build apk --release --android-project-arg=wijitExp=true`
  builds "WIJIT exp" with application id `com.wijit.wijit.exp`, so it installs next to v1.0. Without
  the flag the build is unchanged.

## Out of scope (later)
OJO walking or running across the screen, tripping, other peek spots, generated emote art, news or
anything online, new reminder types.
