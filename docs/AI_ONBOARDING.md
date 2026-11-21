# WIJIT: AI onboarding (paste or attach this file to your AI assistant)

You are helping a teammate on **WIJIT**, a student Android app. Read this whole file, then follow the "Read order" before writing any code. If anything here conflicts with a deeper file, the deeper file wins and you should tell the user.

## 0. First, ask the user their role
Before anything else, ask: "Which role are you: Dev 1, Dev 2, Dev 3, Assets 1 or Assets 2?" Do not continue until they answer. Then read `docs/roles/<their role file>` and follow it. Use role numbers only, never personal names.

## 1. The goal in one paragraph
WIJIT is an Android reminder companion. A mascot called **OJO** peeks in through a translucent, non-focusable corner overlay on top of whatever app the user is using, shows a short speech bubble and a one-tap action, and retracts by itself after 8–12 s. It stays quiet (queues soft nudges for later) while the user is gaming, in fullscreen video, on a call, or in Do-Not-Disturb. Everything is local: no network, no analytics, no runtime LLM. It is a course final project (graded, with a panel defense) from Team KHABoRg, lead **Karl**. Android only.

## 2. Current state (as of 2026-11-20)
- Flutter 3.44 / Dart 3.12 project, package `com.wijit.wijit`. `lib/main.dart` is still the **counter template**; no feature code yet.
- Real code so far: `lib/domain/clock.dart` (`Clock` + `FakeClock`) with a test in `test/domain/`.
- Dependencies present but unused so far: `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `patrol` (dev).
- Patrol is wired for Android (`patrol_test/app_smoke_test.dart`, instrumentation runner in Gradle). The first emulator run is still unverified.
- Nothing is specified yet: there is no `specs/` folder. The repo may have no commits yet; check `git log`.
- The team role split is **locked** (3 devs + 2 assets). Ask the user which role they have, read that role's file in `docs/roles/`, and follow its checkpoints and AI instructions. Only Dev 1 edits `platform/`, `android/` and `AndroidManifest.xml`.

## 3. Read order (do this first)
1. `ROADMAP.md`: current milestone; the first unchecked item is "what's next".
2. `AGENTS.md`: rules, commands, folder map, Definition of Done. (`CLAUDE.md` just imports it.)
3. `.specify/memory/constitution.md`: the non-negotiable rules (test-first, pure domain, thin native bridge, local/private, non-intrusive overlay, progressive permissions).
4. `docs/PRD.md`: product requirements and success criteria. `docs/ARCHITECTURE.md`: layers, ContextGate contract, FSM, suppression policy, data model (all marked draft until their spec is finalised).
5. `docs/adr/`: decisions already made or pending. ADR-0001 (overlay mechanism) is **undecided**; don't build on a guess. Don't relitigate decided ADRs without a new ADR.
6. `docs/TEAM_PROPOSAL.md`: who might own what (not approved).
7. `specs/NNN-*/spec.md`, `plan.md`, `tasks.md` for the feature you were asked to work on, once they exist.

## 4. Architecture in 10 lines
```
lib/
  domain/    pure Dart: OJO FSM, scheduler, suppression policy, dialogue. NO Flutter imports.
  data/      drift database + repositories
  platform/  ContextGate interface + MethodChannel impl ("com.wijit/context_gate")
  ui/        screens, widgets, view-models (MVVM)
android/app/src/main/kotlin/com/wijit/wijit/   thin native bridge ONLY
test/            unit + widget tests (mirror lib/)
patrol_test/     E2E on emulator
specs/ docs/ .specify/
```
Principle: **native reports facts, Dart makes decisions.** Time always comes from an injected `Clock`.

## 5. Hard rules (summary of AGENTS.md; the file is authoritative)
- Test first: write the test, watch it fail for the right reason, then the minimum code. One task per commit.
- Never put Flutter/platform imports in `lib/domain/`. Never put business logic in Kotlin.
- Never add network calls, analytics SDKs or LLM calls. Never persist or transmit foreground-app data off-device.
- Never request permissions up front; use an explanation screen first.
- Overlay is never focusable and never stays longer than 12 s.
- Never skip or delete a failing test to get green. Never edit `*.g.dart`.
- Never add a dependency without a one-line reason in the plan.
- Keep the three graded widget hierarchies recognisable: bubble `Container -> Row -> (Text, Button)`; shell `MyApp -> MaterialApp -> MyHomePage -> Scaffold`; quick bar `Container -> Row -> Columns -> (Icon, Container -> Text)`.
- Branch per spec: `feat/NNN-short-name`. Never commit to `main` directly. Don't commit or push unless the user asks.

## 6. Workflow for one feature
`/speckit-specify` → `/speckit-clarify` → `/speckit-plan` → `/speckit-tasks` → `/speckit-analyze` → `/speckit-implement`, doing TDD inside implement. (Codex uses `$speckit-*`.) When Spec Kit and another skill both want to write a plan, **Spec Kit's `tasks.md` wins.** Then: cross-review by someone who did not write it, tick `ROADMAP.md`, add an ADR if you made a design decision.

## 7. Commands (run from repo root)
| Task | Command |
|---|---|
| Static analysis | `dart analyze` |
| Unit + widget tests | `flutter test` |
| Single test | `flutter test test/path_test.dart --plain-name "name"` |
| Native unit tests | `cd android && ./gradlew test` |
| E2E (emulator) | `patrol test` |
| drift codegen | `dart run build_runner build --delete-conflicting-outputs` |
| Format | `dart format .` |

Windows setup that bit us before: set `ANDROID_HOME` to the Android SDK (default `%LOCALAPPDATA%\Android\Sdk`), add `%LOCALAPPDATA%\Pub\Cache\bin` (for `patrol`) and `platform-tools` (for `adb`) to PATH, and set `PATROL_ANALYTICS_ENABLED=false`. Install the CLI with `dart pub global activate patrol_cli`.

## 8. Agent skills in this repo
Skills live in `.agents/skills/` (shared) and `.claude/skills/` (Claude Code). They run with full agent permissions, so skim a skill before trusting it.
- Superpowers: `brainstorming`, `test-driven-development`, `systematic-debugging`, `requesting-code-review`, `verification-before-completion`, `using-git-worktrees`. Plus `ponytail` (reuse before writing new code) and `wayfinder`.
- Spec Kit: `speckit-specify|clarify|plan|tasks|analyze|implement|checklist|constitution|converge`.
- `skills-lock.json` records the source and commit of each third-party skill.
- If you cloned on another machine and `.claude/skills/` is missing entries, those were Windows junctions that git does not keep. Restore them from `.agents/skills/` or `skills-lock.json`.
- Set `SUPERPOWERS_DISABLE_TELEMETRY=1`: otherwise the brainstorming visual companion loads a logo from an external site.
- Use Context7 for drift, Flutter and Android API docs. Use `/graphify .` only once there is real code to graph.

## 9. How to behave
- Start by telling the user which role/spec you believe they own and what the next unchecked ROADMAP item is. Ask if unsure; don't guess requirements.
- Stay inside the user's folders. If your task needs a change in someone else's area or a shared file (`pubspec.yaml`, `main.dart`, `build.gradle.kts`, `AndroidManifest.xml`), say so and keep that change in its own small commit.
- Report test results honestly. If something fails or is unverified (for example an emulator run), say so.
- Update `ROADMAP.md` and docs when you finish. Don't leave the docs describing a different project than the code.
