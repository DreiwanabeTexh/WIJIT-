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

- [x] Passed on the emulator (date, device): 2026-12-08, Pixel 8 AVD (API 34), 1/1 in 58 s, run by Dev 1.
- [ ] Passed on the test phone (date, device): not run. Patrol installs a debug build over the signed release, which would wipe the app; the manual check below covers the phone.

## 2. Manual (real phone, real game)

Setup:
1. Install the app, finish onboarding, allow "Display over other apps" and usage access.
2. Settings → Permissions: turn **Keep OJO running** on. Gaming Gate on (the default).
3. Have a water reminder due soon. Either wait, or on an emulator move the clock:
   `adb shell settings put global auto_time 0`, then `adb shell cmd alarm set-time <epoch ms>`
   (about 61 min after the water reminder was created). Set `auto_time` back to `1` afterwards.

Steps:
- [x] Open a real game (one Android lists as a game) **before** water is due, and keep playing for at
      least 3 minutes past the due time. **Expected:** OJO never peeks.
- [x] In the app's hub, the queue lists the held water nudge (check after leaving the game, or from
      the recent-apps switcher).
- [x] Leave the game (go Home). **Expected:** within about 1 minute (two free 30 s checks), OJO peeks
      once with a welcome-back line and the happy pose.
- [x] Only that one bubble appears, and it retracts by itself in 8–12 s if not tapped.
- [x] The bubble does not take focus: the phone stays usable while it is up.

Result (date, phone, game, who ran it): 2026-12-08, TECNO CL8 (Android 16), release build 2004, a real
Play Store game, run by Dev 1 with the lead. The phone clock was moved ~45 min forward during the game so
water and stretch came due (restored after). About 3 min with both due during the game: no bubble. The
lead pressed Home at 17:31:51; one bubble peeked ~46 s later and retracted after 10 s; no second bubble.
The Queue then still listed the other held nudge (stretch), as D8 says (only one comes back). Not
confirmed: which line the bubble used (the logs don't say) and tapping its button.

## 2b. Other busy states (real phone, 2026-12-08, TECNO CL8, release build 2009, Dev 1 with the lead)

The phone clock was moved forward so a soft nudge came due during each state (restored after).
- [x] **DND** on: no bubble for 95 s; DND off: OJO peeked ~33 s later.
- [x] **Fullscreen video** (YouTube, landscape, playing): no bubble for 100 s; the Queue listed water as
      "Suppressed: Fullscreen video"; after leaving, the welcome-back bubble "You're back! Grab a drink?" showed.
- [x] **Call** (Messenger call, audio mode IN_COMMUNICATION): no bubble for 80 s; the Queue listed stretch
      as "Suppressed: Active call"; after the call OJO peeked with it.
- [x] **Tapping the button**: tapping the pill reported `actionTapped`.
- Note for testers: moving the clock **backwards** can make a held nudge look older than the last
  welcome-back, so it is passed over (D11) until the brain restarts. A normal clock never goes back.

## 3. Afterwards

- [x] Both sections above pass → tick Milestone 2 in `ROADMAP.md` and checkpoint 7 in
      `docs/roles/dev2-brain-scheduler.md`.
