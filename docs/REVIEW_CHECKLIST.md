# Review checklist (Dev 1 is the review gate)

Use this on every pull request. Pairs: Dev 1 ↔ Dev 2, Dev 3 reviews Assets 1 and Assets 2, Assets 1 ↔ Assets 2 read each other's UI. Dev 1 takes a final look at anything near the overlay, `lib/main.dart`, `android/` or the contracts.

## 1. Does it do what the spec says?
- [ ] The PR names its spec (`specs/NNN-*`) and the checkpoint it ticks in `docs/roles/`.
- [ ] Every acceptance scenario in `spec.md` is covered by a test or by a recorded device check in `verification.md`.
- [ ] Anything not verified is listed honestly (not hidden).

## 2. Project rules (`CONTRIBUTING.md`, constitution)
- [ ] Test-first: tests exist and would fail without the code.
- [ ] `lib/domain/` has no Flutter or platform imports; time comes from `Clock`.
- [ ] Kotlin only reports facts; no decisions or business rules in native code.
- [ ] No network calls, analytics or runtime LLM; foreground-app data is never saved or sent.
- [ ] No permission is requested up front; explanation first, app works if refused.
- [ ] The overlay is never focusable and never stays longer than 12 s.
- [ ] No new dependency without a one-line reason in the plan.
- [ ] Graded hierarchies still recognisable: speech bubble `Container -> Row -> (Text, Button)`; shell `MyApp -> MaterialApp -> MyHomePage -> Scaffold`; quick-reminder bar `Container -> Row -> Columns -> (Icon, Container -> Text)`.

## 3. Contracts and shared files
- [ ] If `ContextGate` or the channel changed, the change is additive and noted in `specs/004-context-gate/contracts/context-gate-channel.md`, and the other roles were told.
- [ ] `pubspec.yaml`, `lib/main.dart`, `AndroidManifest.xml`, `ROADMAP.md` changes are small and in their own commit; only Dev 1 edits the manifest permissions.
- [ ] Generated `*.g.dart` files are not hand-edited.

## 4. Run it
- [ ] **The CI checks on the pull request are green** (`Analyze and Flutter tests`, `Kotlin unit tests`; about 8 minutes). Do not merge on red. CI does not replace the device checks below.
- [ ] `dart analyze` clean, `flutter test` green, `cd android && ./gradlew test` green if native code changed.
- [ ] For anything that touches the device: install the release build on a clean phone and run the relevant flow (see `docs/SETUP.md` Verify and the spec's `verification.md`).

## 5. Role-specific
- **Dev 2's PRs:** the behaviour decisions (rules, tone, edge cases) are recorded in `docs/roles/dev2-notes.md` and Dev 2 can explain the code.
- **Assets PRs:** placeholder file names unchanged; the speech bubble still takes only text, a button label and a callback.

## 6. Before merging
- [ ] The role file and `ROADMAP.md` ticks match what actually works.
- [ ] No secrets, keystores or personal data committed (`android/key.properties`, `*.jks`, screenshots of a personal phone).
- [ ] Merge into `main` through the PR; never push to `main` directly.
- [ ] After merging, regenerate the dashboard: `dart run tool/progress.dart`, then commit `docs/PROGRESS.md` (small docs PR).
