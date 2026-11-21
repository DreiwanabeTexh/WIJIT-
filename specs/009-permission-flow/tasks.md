# Tasks: Progressive Permission Flow (spec 009)

- [x] **T1 PermissionViewModel.** Test `permission_view_model_test.dart`: refresh reflects the gate and requests nothing; explain then confirm requests exactly that permission once; decline requests nothing; confirm twice requests once until resume; resume after granting shows granted; resume without granting shows not granted; a failing request does not crash.
- [x] **T2 Screens.** Test `permission_screens_test.dart`: list shows both permissions and their state; tapping one shows the explanation with Continue and Not now; Continue calls the gate, Not now does not; opening the section requests nothing.
- [x] **T3 App shell + wiring.** Test `widget_test.dart` (replaces the counter test): `MyApp -> MaterialApp -> MyHomePage -> Scaffold` hierarchy; shows the permissions section; "Show OJO" with overlay permission missing shows the explanation message and does not crash; with it granted calls `showOverlay`. `lib/main.dart` builds the real gate.
- [x] **T4 Device proof.** Fresh install: no permission screen opens by itself; Continue opens settings once; grant then return shows granted; refuse then return shows not granted; "Show OJO" works with permission and explains without. Record in `verification.md`.
- [x] **T5** `dart analyze`, `flutter test`, `./gradlew test` green; tick checkpoint 5.
