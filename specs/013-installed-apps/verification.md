# Verification: Installed apps list (spec 013)

Date: 2026-11-22. Physical phone (Android 15). Dev check screen `tool/apps_debug.dart`, which prints only counts and yes/no spot checks (no app names).

## Automated
`flutter test` (installed app map parsing and equality, fake, channel client incl. malformed items and failures, purity), `./gradlew test` (7 new `InstalledAppListTest`: sort ignoring case, WIJIT excluded, one entry per package, name fallback, game mark by category or curated list, unknown stays unknown, empty input), `dart analyze` clean.

## On the phone
| Spec item | Result |
|---|---|
| Lists the launchable apps (US1, SC-001) | 111 apps; every package unique; sorted by name (case-insensitive); Settings present; WIJIT not in the list |
| Games are marked (US2, SC-002) | Roblox (curated list) marked a likely game; Settings marked not a game; 11 apps marked as games; 0 apps with an unknown mark |
| No new permission (FR-005) | works with the existing launcher-app visibility rule from spec 004 |
| Speed (SC-004) | built off the main thread; 0.74-0.85 s typically over 4 runs, one run 1.36 s (before loading names in parallel it was 0.8-2.0 s); the screen should show a loading state |
| Failure handling | unit tests: native failure, missing native side and malformed items give an empty or shortened list, never a crash |

## Not verified
- Other phones and Android versions (only one phone); a phone with hundreds of apps may be slower.
- Apps without a launcher entry (background-only packages) are intentionally not listed.
- Icons are not included.
