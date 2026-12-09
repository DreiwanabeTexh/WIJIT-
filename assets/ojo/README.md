# OJO art

Final 3D poses from Assets 2 (2026-12-07), resized to 512x512 with a small transparent margin. On 2026-12-09 the six key frames were swapped for the baseline-aligned versions from the animation pack (same names, same art, feet on the same line so frames never jump when swapped). `ojo_peek.png` is cut off at the bottom on purpose: OJO peeks in from the corner. To change a pose, **replace the file and keep the same name**; nothing else needs to change.

| File | When OJO shows it (provisional, Dev 2 confirms from the state machine) |
|---|---|
| `ojo_idle.png` | resting / default |
| `ojo_peek.png` | peeking in with a nudge |
| `ojo_talk.png` | speaking, waiting for an answer |
| `ojo_happy.png` | the user acted (tapped the button) |
| `ojo_sleepy.png` | snoozed |
| `ojo_shh.png` | suppressed while the user is busy (gaming, call, video, Do Not Disturb) |

## Animation frames (`assets/ojo/frames/`)

Three extra 512x512 blink frames, aligned on the same baseline as the key frames. The schedule (which frame when) is `ojoFrameAt` in `lib/overlay/ojo_frames.dart`; the overlay's peek timeline is `lib/overlay/peek_timeline.dart`.

| Frame | Used by |
|---|---|
| `idle2`, `blink` | idle (standing, blinks every 2.5-5 s) |
| `peek_blink` | peek (blinks every 2.5-5 s) |

Only blinks swap pictures, because they change the eyes alone. Swapping between different full drawings (the pack's wave, walk and dozing frames) looked like OJO glitching on a real phone, so those were dropped; happy, talk, sleepy and shh hold their key frame and move with smooth transforms instead.

`ojo_peek2` from the pack is not bundled either. The animation only plays where `Ojo(float: true)` is used and the phone's "remove animations" setting is off; otherwise the key frame shows.

Format for replacements: PNG, 512x512, transparent background, OJO centred with a small margin, readable at 56 dp (it is shown that small next to the overlay bubble) and over light and dark apps. Keep each file small (the overlay engine already costs about +38 MB while a bubble shows).

The code that loads them: `assets/ojo/ojo_<pose>.png` in `lib/overlay/overlay_entrypoint.dart` (a missing or oddly named pose shows nothing instead of crashing). To add a pose, add the file with a new lowercase name and use that name as the `pose` in an overlay request.

The launcher icons in `android/app/src/main/res/mipmap-*/ic_launcher.png` are provisional too.

The older code-drawn placeholder set can still be regenerated: `flutter test tool/art/export_ojo_art_test.dart` (drawing code: `tool/art/ojo_painter.dart`).
