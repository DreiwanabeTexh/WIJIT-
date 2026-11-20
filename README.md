# WIJIT: Pocket-Sized Companion for Everyday Habits and Reminders

WIJIT is a corner-peeking companion-pet reminder app for Android. Instead of a jarring full-screen alarm, a small mascot named **OJO** peeks in from the corner of the screen over whatever app you're using, says something short ("Had some water lately?"), offers a one-tap reply ("In a bit"), and slips away on its own. It is built as an empathetic accountability buddy, not a lockout tool.

> **Status: early development (Milestone 0, foundations).** The app is still the Flutter counter template, and the design, architecture and roadmap are written but not yet built. See [`ROADMAP.md`](ROADMAP.md) for what's done and what's next.

**Project:** App Dev Final Project · **Team:** KHABoRg · **Initial deployment:** BatStateU (CICS) · **Platform:** Android only

## Why WIJIT exists
Smartphone users, especially students, gamers and young professionals, spend 5–10 hours a day on their phones and struggle to keep up basic self-care and time awareness. The usual fixes fail at the behavioral level:

| Problem | What goes wrong |
|---|---|
| **The alarm bottleneck** | Stock alarms and calendar alerts are cold and get swiped away in under a second. |
| **Punitive friction** | Digital Wellbeing and app timers feel like punishment. Users tap "Ignore for today" and eventually turn them off. |
| **The visibility gap** | Habit trackers only work if you remember to open them, so streaks break within days. |

WIJIT goes to the user instead, gently, and only when it won't get in the way.

## What it does
Four pillars:

- **A. Corner-peeking overlay (the Nudge Engine).** OJO appears in a translucent window anchored to the bottom-left or bottom-right corner, with a contextual pose, a short speech bubble and a one-tap micro-action. It never steals focus from the app underneath and auto-retracts after **8–12 seconds** if ignored.
- **B. Full reminder spectrum (the core logic).** A deterministic system covers **soft wellness nudges** (water, stretching, bedtime wind-down, doomscrolling and screen-time limits) and **hard schedule reminders** (alarms, medications, events such as birthdays).
- **C. Smart context suppression (the "Gaming Gate").** A native background check detects a mobile game in the foreground, fullscreen landscape video, an active call, or Do-Not-Disturb. While you're busy, soft pop-ups are suppressed and **queued** for later.
- **D. In-app Sanctuary (the management hub).** The Flutter main app, where you interact with OJO, customise reminder intervals, see reminders deferred during gaming, manage notes and timers, and set your "Quiet Apps" blocklist.

Also in scope: notes, alarm, timer, meds, and events/schedules.

## How it's built
A hybrid layered architecture, chosen for performance and battery life:

```
Flutter / Dart (~90%)   UI, MVVM state, OJO's finite state machine, scheduler, suppression rules
        │  MethodChannel "com.wijit/context_gate"
Kotlin (~10%)           thin native bridge: reports facts (foreground app, call, DND, fullscreen), shows the overlay
        │
SQLite via drift        100% local storage
```

- **Native reports facts; Dart makes decisions.** All logic stays testable in plain Dart.
- **Local and private.** There is no network access, no analytics and no runtime LLM. Foreground-app data is evaluated on the device and never leaves it.
- **Progressive permissions.** `SYSTEM_ALERT_WINDOW` (overlay) and `PACKAGE_USAGE_STATS` (gaming gate) are requested only when needed, with a plain explanation first.
- Supports **SDG 3 (Good Health and Well-being)**: hydration, medication adherence, and less late-night doomscrolling.

Course requirement: the UI deliberately uses the three class-lecture widget hierarchies. The speech bubble is `Container -> Row -> (Text, Button)`, the app shell is `MyApp -> MaterialApp -> MyHomePage -> Scaffold`, and the quick-reminder bar is `Container -> Row -> Columns -> (Icon, Container -> Text)`.

Details: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) · decisions: [`docs/adr/`](docs/adr/)

## Roadmap
| Phase | Goal | Milestones |
|---|---|---|
| **1. Core engine** | Sanctuary UI plus the Kotlin bridge that spawns the overlay | M0–M1 |
| **2. Logic and Gaming Gate** | Deterministic FSM; suppression tested against popular apps for zero interruptions | M2–M3 |
| **3. Closed campus beta** | APK to peers at CICS; feedback on pop-up timing, interaction rate and non-intrusiveness | M4 |
| **4. Final defense** | Present the finished app to the academic panel | M5 |

The detailed checklist and spec index are in [`ROADMAP.md`](ROADMAP.md). Success means the overlay never takes focus and retracts in 8–12 s, no soft nudges appear during a game, fullscreen video, call or DND, and everything works offline.

**Out of scope for the MVP:** iOS, cloud sync or accounts, any runtime LLM, and hard lockouts of other apps.

## Getting started
Requirements: Flutter 3.44+ (Dart 3.12+), the Android SDK, and an Android device or emulator.

```bash
flutter pub get
flutter run                 # run the app
dart analyze                # static analysis
flutter test                # unit + widget tests
patrol test                 # end-to-end tests on an emulator (see below)
dart run build_runner build --delete-conflicting-outputs   # drift codegen
```

For Patrol on Windows: set `ANDROID_HOME` (default `%LOCALAPPDATA%\Android\Sdk`), add `%LOCALAPPDATA%\Pub\Cache\bin` and the SDK's `platform-tools` to `PATH`, install the CLI with `dart pub global activate patrol_cli`, and set `PATROL_ANALYTICS_ENABLED=false`.

## Repository map
```
lib/domain/        pure Dart: FSM, scheduler, suppression policy (no Flutter imports)
lib/data/          drift database and repositories
lib/platform/      ContextGate interface and MethodChannel implementation
lib/ui/            screens, widgets, view-models
android/           thin Kotlin bridge only
test/, patrol_test/  unit/widget tests and end-to-end tests
docs/              PRD, architecture, ADRs, team proposal, AI onboarding
.specify/, specs/  Spec Kit constitution, templates and feature specs
```
Only `lib/domain/clock.dart` exists so far. The other folders are the target layout.

## Working on this project
- **Start with** [`ROADMAP.md`](ROADMAP.md) (what's next), then [`AGENTS.md`](AGENTS.md) (rules, commands, Definition of Done) and [`.specify/memory/constitution.md`](.specify/memory/constitution.md) (non-negotiables).
- **Using an AI assistant?** Give it [`docs/AI_ONBOARDING.md`](docs/AI_ONBOARDING.md); it carries the full context, rules and workflow.
- **Product requirements:** [`docs/PRD.md`](docs/PRD.md), the markdown version of the team's Master Docs proposal.
- **Workflow:** spec, plan, tasks, then test-first implementation on a `feat/NNN-short-name` branch, with cross-review before merging.
- **Team split:** proposed in [`docs/TEAM_PROPOSAL.md`](docs/TEAM_PROPOSAL.md), not yet approved.

## Team KHABoRg
Bool, Regina Annemarie I. · Bueno, Sebastian Miguel A. · De Castro, Aldred Laurenze C. · Fanoga, Haidie N. · Talagtag, Karl Andrei C. (lead)
