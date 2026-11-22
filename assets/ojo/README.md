# OJO art (PROVISIONAL placeholders)

These six pictures were drawn in code by Dev 1 so the team can see the app before the real art exists. **Assets 2 replaces the files; keep the same names** and nothing else needs to change.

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

Regenerate the provisional set: `flutter test tool/art/export_ojo_art_test.dart` (drawing code: `tool/art/ojo_painter.dart`).
