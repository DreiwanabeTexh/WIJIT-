# Verification: Milestone 2 exit (checkpoint 7)

Proves SC-001 (zero soft bubbles during a game) and SC-002 (at most one welcome-back bubble after)
on a device. Owner: Dev 2, run with Dev 1.

## 1. Automated (Patrol, emulator or test phone)

```
patrol test --target patrol_test/milestone2_game_session_test.dart --device emulator-5554
```

While it starts, grant the overlay (Patrol reinstalls the app, which clears it):
`adb shell appops set com.wijit.wijit SYSTEM_ALERT_WINDOW allow`.

The test uses the real overlay and pretends only the "game in front" fact (`PretendGameGate`). It
checks: water due during the game is held with reason *game*; no bubble for 13 s while gaming; nothing
on the first free check (D25); one `happy` welcome-back bubble on the second, which retracts in 7–13 s.

- [ ] Passed on the emulator (date, device):
- [ ] Passed on the test phone (date, device):

## 2. Manual (real phone, real game)

Setup:
1. Install the app, finish onboarding, allow "Display over other apps" and usage access.
2. Settings → Permissions: turn **Keep OJO running** on. Gaming Gate on (the default).
3. Have a water reminder due soon. Either wait, or on an emulator move the clock:
   `adb shell settings put global auto_time 0`, then `adb shell cmd alarm set-time <epoch ms>`
   (about 61 min after the water reminder was created). Set `auto_time` back to `1` afterwards.

Steps:
- [ ] Open a real game (one Android lists as a game) **before** water is due, and keep playing for at
      least 3 minutes past the due time. **Expected:** OJO never peeks.
- [ ] In the app's hub, the queue lists the held water nudge (check after leaving the game, or from
      the recent-apps switcher).
- [ ] Leave the game (go Home). **Expected:** within about 1 minute (two free 30 s checks), OJO peeks
      once with a welcome-back line and the happy pose.
- [ ] Only that one bubble appears, and it retracts by itself in 8–12 s if not tapped.
- [ ] The bubble does not take focus: the phone stays usable while it is up.

Result (date, phone, game, who ran it):

## 3. Afterwards

- [ ] Both sections above pass → tick Milestone 2 in `ROADMAP.md` and checkpoint 7 in
      `docs/roles/dev2-brain-scheduler.md`.
