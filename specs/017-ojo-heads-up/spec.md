# Spec 017: OJO's heads-up (experimental build)

**Status:** built on `feat/017-ojo-heads-up` (experimental). **Owner:** Dev 3, for Dev 2 to review (D48).

## Why
Events and birthdays stored a "remind me before" time, but nothing ever used it: no nudge, no
alarm. Meds and alarms only rang at their exact time. The user wants a heads-up such as "group
call in 30 minutes" or "medicine in an hour".

## What
OJO peeks once, before:
- **an event:** its own "remind before" minutes (60 by default) up to its start;
- **an all-day event or birthday:** "Today: …" from 9:00 to 21:00 on the day;
- **a med dose:** 1 hour before, unless the dose was already marked taken in the 2 hours before;
- **an alarm:** 30 minutes before.

Lines: `Group call: video edit in 30 min 📅`, `Losartan 50 mg in 1 h 💊`,
`Morning class in 30 min ⏰`, `Today: Lola's birthday! 🎂`. The time left is rounded to 5 minutes;
titles over 23 characters are cut. Button: "Got it!". Pose: talk. In "Mix it up" spots it uses the
calm spots (no walk, run or trip).

## Rules
1. Shown only when the phone is free (no game, call, DND, fullscreen video or quiet app) and no other
   bubble is up. A busy phone delays it; once the thing starts it is dropped.
   It cuts in while a reminder only waits on its snooze; the reminder comes back as before
   (`OjoStateMachine.cutIn`).
2. Not affected by the chat switch or the minimal tone: it is information, not a chat.
3. Said once per occurrence (kept in memory: a restart of the background service can repeat one
   that is still open).
4. Afterwards chats keep the same 20-minute quiet as after a reminder.
5. Nothing is stored: the heads-up is read fresh from events, meds and alarms on every check.

## Code
- `lib/domain/heads_up.dart`: `HeadsUp`, `HeadsUpSource`, `headsUpChat()` (pure Dart).
- `lib/data/features/heads_up_feed.dart`: `HeadsUpFeed` reads events, meds and alarms.
- `lib/domain/ojo_brain.dart`: `_offerHeadsUp()` after the reminders, before chats.
- `lib/background/brain_runner.dart`: gives the real brain the feed.

## Tests
`test/domain/heads_up_test.dart`, `test/data/features/heads_up_feed_test.dart`, and the
"heads-ups" group in `test/domain/ojo_brain_test.dart`.
