# Tasks: Installed apps list (spec 013)

- [x] **T1 Dart contract.** Tests: `installed_app_test` (map parse incl. missing name falls back to the package, null/true/false game mark, equality), `fake_installed_apps_test`, `method_channel_installed_apps_test` (parses the list, empty on failure or missing native side, ignores malformed items), purity additions.
- [x] **T2 Kotlin list builder.** Test `InstalledAppListTest`: sorted by name ignoring case, deduped by package, WIJIT excluded, empty name falls back to package, game mark true by category or curated list, null when unknown.
- [x] **T3 Native handler + registration.** `InstalledAppsHandler` (`com.wijit/apps`, background thread), registered in `MainActivity`. Proof: build + T4.
- [x] **T4 Device proof.** On the phone: contains Settings and a known game (marked), excludes WIJIT, sorted, unique, fast. Record in `verification.md`.
- [x] **T5** all checks green; ROADMAP row 013; note the contract for Assets 1/Dev 3/Dev 2; add the Dev 2 design note (queued nudges after a game).
