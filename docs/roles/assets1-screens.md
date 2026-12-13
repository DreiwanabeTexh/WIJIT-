# Assets 1: Screens

**Assigned to:** Assets 1

## What this role is
Assets 1 builds everything the user sees inside the app: the Sanctuary hub and app shell, the quick-reminder bar, the screens for notes, alarm, timer, meds and events, and the permission explanation screens. You start with Dev 3's **fake view-models**, so you never wait for the database.

**Problem to solve:** make the app clear and easy to use.

## Specs owned
**007** Sanctuary hub UI, **008 screens**, the quick-reminder bar, and the **009** permission explanation screens.

## Folders
- You own: screens and widgets in `lib/ui/`, and `test/ui/` (widget tests).
- Do not edit view-model files (Dev 3), `lib/domain/` (Dev 2), `android/` or `lib/platform/` (Dev 1).
- Use assets only through the agreed file names in `assets/` (owned by Assets 2).

## Graded widget hierarchies (course requirement)
Keep these recognisable in code:
- App shell: `MyApp -> MaterialApp -> MyHomePage -> Scaffold`
- Quick-reminder bar: `Container -> Row -> Columns -> (Icon, Container -> Text)`
(The speech bubble `Container -> Row -> (Text, Button)` is built by Assets 2.)

## AI instructions
- Read `CONTRIBUTING.md` first. Follow the MVVM rule: widgets read from a view-model and never touch the database.
- Build against Dev 3's fake view-models. Do not create your own data classes for the same thing.
- Use placeholder images under the final file names until Assets 2 delivers art.
- Request permissions only from the explanation screens, never up front.
- Write a widget test for each screen. Follow the Spec Kit flow and write the failing test first.

## First step (do this before coding each spec)
```
/speckit-specify Spec 007: Sanctuary hub UI shell with the widget hierarchy MyApp -> MaterialApp -> MyHomePage -> Scaffold, showing fake data from Dev 3's fake view-models. Use feature number 007 and short name sanctuary-hub. Source: docs/PRD.md.
```
Then the same for the quick-reminder bar and the notes, alarm, timer, meds and events screens (spec 008 screens, number 008) and the permission explanation screens (spec 009 screens, number 009; coordinate with Dev 1 so you do not create two specs with the same number: write your part as a section in Dev 1's 009 spec instead). **Spec numbers must match `ROADMAP.md`.** Spec Kit auto-numbers specs, and parallel branches would all become `001`. Always tell it the number explicitly (for example "use feature number 004 and short name context-gate"; the script supports `-Number`).

## Checkpoints
*Status 2026-12-08: checkpoints 1–5 were built by Dev 1 from Assets 1's Figma design (PR #35, see `docs/UI_REPLICATION.md`) and are ticked as done.*
- [x] **1. App shell + hub.** `MyApp -> MaterialApp -> MyHomePage -> Scaffold` with the Sanctuary hub, using fake data. *Done when:* the app runs and a widget test checks the hierarchy.
- [x] **2. Quick-reminder bar.** `Container -> Row -> Columns -> (Icon, Container -> Text)`. *Done when:* the bar renders from a fake view-model and has a widget test.
- [x] **3. Feature screens.** Notes, alarm, timer, meds, events. *Done when:* each screen has a widget test and works with fake data.
- [x] **4. Permission explanation screens.** One for overlay, one for usage access, with plain wording and a clear "continue" button. *Done when:* Dev 1 can call them before requesting a permission.
- [x] **5. Connect to real view-models.** Replace the fakes once Dev 3 finishes checkpoint 3. *Done when:* the screens work with real data, and `flutter test` is green.

## Hand-offs
- From Dev 3: fake view-models (week 1), then real ones.
- From Assets 2: OJO art and file names.
- To Dev 1: the permission explanation screens.

## Quiet Apps screen: the app list now exists (added by Dev 1)
`InstalledApps.launchableApps()` (`lib/platform/installed_apps.dart`, with `FakeInstalledApps` for widget tests) returns the apps the user can open as `{packageName, label, isGameLikely}`, sorted by name, without WIJIT. `isGameLikely == true` lets you offer an "add all games" shortcut. It takes about a second on a phone, so show a loading state. The picks are stored through Dev 3's `quiet_apps` repository (ask Dev 3 for the view-model); icons are not included. Spec: `specs/013-installed-apps/`.
