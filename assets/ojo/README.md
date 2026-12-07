# OJO art (TEMPORARY)

These six pictures are cut from the team's 3D OJO pose sheet, used until Assets 2's final art is ready. **Assets 2 replaces the files; keep the same names** and nothing else needs to change.

Mapping used from the sheet: idle → `ojo_idle`, happy → `ojo_happy`, excited → `ojo_peek`, cheering → `ojo_talk`, relaxed → `ojo_sleepy`, listening → `ojo_shh`. The app screens also use them (`lib/ui/widgets/ojo.dart`).

| File | When OJO shows it (provisional, Dev 2 confirms from the state machine) |
|---|---|
| `ojo_idle.png` | resting / default |
| `ojo_peek.png` | peeking in with a nudge |
| `ojo_talk.png` | speaking, waiting for an answer |
| `ojo_happy.png` | the user acted (tapped the button) |
| `ojo_sleepy.png` | snoozed |
| `ojo_shh.png` | suppressed while the user is busy (gaming, call, video, Do Not Disturb) |

Format for replacements: PNG, 512x512, transparent background, OJO centred with a small margin, readable at 56 dp (it is shown that small next to the overlay bubble) and over light and dark apps. Keep each file small (the overlay engine already costs about +38 MB while a bubble shows).

The code that loads them: `assets/ojo/ojo_<pose>.png` in `lib/overlay/overlay_entrypoint.dart` (a missing or oddly named pose shows nothing instead of crashing). To add a pose, add the file with a new lowercase name and use that name as the `pose` in an overlay request.

The launcher icons in `android/app/src/main/res/mipmap-*/ic_launcher.png` are provisional too.

The older code-drawn placeholder set can still be regenerated: `flutter test tool/art/export_ojo_art_test.dart` (drawing code: `tool/art/ojo_painter.dart`).
