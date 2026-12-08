# UI replication: Figma Make design → Flutter

The Assets team's Figma Make prototype ("WIJIT Companion App") rebuilt in Flutter on branch `feat/ui-figma-replication`. The real screens are wired to Dev 3's view-models and data. The prototype's demo-only fakes are not ported: the mock host apps, the mock Android settings and the fake game.

## Screens

| Figma screen | Flutter | Data |
|---|---|---|
| Splash, Login/Sign up, Meet OJO, Choose, Permission ×2, Privacy, Ready | `lib/ui/screens/onboarding/` | `UiPrefs` (picks, profile); `PermissionViewModel` (real explain → settings → re-check on resume) |
| Home / Sanctuary (hero, deferred card, quick bar, Today) | `sanctuary_screen.dart` | `RepositoryHubViewModel`, meds adherence, `buildToday` |
| Reminders (Wellness / Schedule, edit sheet) | `reminders_screen.dart`, `reminder_editor.dart` | reminders, alarms, meds, events VMs |
| Add reminder (3 steps + success) | `add_reminder_screen.dart` | `saveDraft` → the matching VM |
| Notes & Timers (notes, timers, alarms) | `notes_timers_screen.dart` | notes, timer, alarm VMs |
| Queue (waiting, snoozed) | `queue_screen.dart` | hub deferred queue; snooze kept in `UiPrefs` |
| Settings (OJO & peek, Permissions, General) | `settings_screen.dart` | hub settings (corner, retract 8–12 s), permissions, background mode |
| Quiet Apps | `quiet_apps_screen.dart` | `RepositoryQuietAppsViewModel` (installed apps) |
| Overlay bubble | `lib/overlay/overlay_entrypoint.dart` | unchanged request contract; restyle only |

The graded hierarchies are kept, and tests in `test/widget_test.dart` and `test/overlay/` check them: `MyApp → MaterialApp → MyHomePage → Scaffold`, the speech bubble `Container → Row → (Text, Button)`, and the quick-reminder bar `Container → Row → Columns → (Icon, Container → Text)`.

## Changes from the design (decided by Dev 1)

- **Login / Sign up → local profile.** WIJIT has no accounts and no network. The screen keeps a first name on the phone and offers "Continue as guest".
- **Mascot art is temporary.** `assets/ojo/*.png` are cut from the 3D OJO pose sheet until Assets 2's final art is ready. See `assets/ojo/README.md`.
- Queue items never show app names. Foreground-app data is never stored.

## What is wired to behaviour, and what stays UI-only

Most of these settings live in `UiPrefs`, a JSON file in the app's private storage. `StoredNudgeSettings` hands them to `BrainRunner`, so the background engine now reads:

- OJO tone (Cheerful / Chill / Minimal) and per-reminder pose
- active hours (start / end) per soft reminder
- Gaming Gate on/off and "Suppress when" switches (games, video, calls, DND)
- the user's own "What OJO says" line, mixed into OJO's lines (D32)

Still UI-only: done marks and the 15-minute queue snooze.

The four notification toggles (firm reminders as notifications, vibration, peek chime, morning summary) were never wired, so they were removed from Settings before the beta. `UiPrefs.notify` is kept only so older saved JSON still loads.

## New dependency

`lucide_icons_flutter` provides the design's icon set (Lucide). Flutter's Material icons do not match it, and drawing ~60 icons by hand isn't worth it. The package is icons only: no network and no native code.

## Fonts

The licence files are kept next to the fonts in `assets/fonts/`.

- **Concert One** (headings) is under the SIL Open Font License.
- **Sinar Grotesk Condensed** (body text) is a **trial for personal use only**, from befonts.com. The team uses it because this is a school project that won't be sold or published. **Replace it before any public or store release.** The trial files have only 74 characters.
- **Barlow Semi Condensed** (OFL) fills in the characters Sinar Grotesk lacks, such as `:` `'` `“` `·` `–`. It is set as `WjFonts.sansFallback`.

## Checked so far

- `flutter test`: 348 passing, `dart analyze` clean.
- Run by hand on the Pixel 8 emulator (Android 16, debug build):
  - onboarding works end to end, including the real "Display over other apps" grant: it shows Granted after returning
  - home shows the saved name and the seeded reminders
  - the Reminders, Notes & Timers, Settings and Add reminder screens open
  - "Test a peek" shows the restyled overlay bubble over the app
  - Screenshots stayed local and were not committed.

## Not verified yet

- Not run on a real phone. Not compared side by side with every Figma frame. Not every button was tapped on the emulator: edit sheets, timers, the queue with real items and Quiet Apps were not exercised by hand. Widget tests cover the main paths.
- The Patrol tests (`patrol_test/`) were updated for the new onboarding but have not been run.
- Dark mode was only checked in widget tests.
