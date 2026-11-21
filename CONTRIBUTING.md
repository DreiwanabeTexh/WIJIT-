# AGENTS.md: WIJIT

Single source of truth for every coding agent (Codex CLI, Claude Code, others). `CLAUDE.md` just imports this file.

## First thing every AI agent must do: ask who the user is
Before reading further, answering questions or touching any file, **ask the user which role they are: Dev 1, Dev 2, Dev 3, Assets 1 or Assets 2.** Do not guess and do not continue until they answer. Then read that role's file in `docs/roles/` and follow its checkpoints and "AI instructions". Stay inside that role's folders. Roles are identified by number only, never by personal names; do not ask for or write real names into the repo.

## What this is
WIJIT is an Android reminder companion. A mascot (**OJO**) peeks in through a translucent corner overlay with short, non-intrusive nudges, and stays quiet while the user is gaming, on a call, in fullscreen video or in DND. Full requirements: `docs/PRD.md`. Architecture: `docs/ARCHITECTURE.md`. What to do next: `ROADMAP.md`.

## Where to look, in order
0. New to the repo, or handing it to your own AI? Start with `docs/AI_ONBOARDING.md`.
0.4. `docs/SETUP.md`: machine setup and verification.
0.5. `docs/roles/README.md` and your role file: your checkpoints and what you own.
1. `ROADMAP.md`: the current milestone and the next unchecked spec. **"What's next?" is answered from here.**
2. `.specify/memory/constitution.md`: non-negotiable rules.
3. `specs/NNN-*/spec.md`, `plan.md`, `tasks.md`: the active feature.
4. `docs/adr/`: decisions already made. Don't relitigate them without a new ADR.

## Stack
Flutter/Dart (UI, MVVM, FSM) · Kotlin MethodChannel `com.wijit/context_gate` · drift (SQLite), local only · Android only.

## Folder map (target)
```
lib/
  domain/        # pure Dart: FSM, scheduler, suppression rules. NO Flutter imports.
  data/          # drift database, repositories
  platform/      # Dart interface + MethodChannel impl for context_gate
  ui/            # screens, widgets, view-models (MVVM)
android/app/src/main/kotlin/.../  # thin native bridge only
test/            # unit + widget tests, mirrors lib/
integration_test/ or patrol_test/ # E2E
specs/  docs/  .specify/
```

## Commands (run from repo root once the Flutter project exists)
| Task | Command |
|---|---|
| Static analysis | `dart analyze` |
| Unit + widget tests | `flutter test` |
| Single test | `flutter test test/path_test.dart --plain-name "name"` |
| Native unit tests | `cd android && ./gradlew test` |
| E2E (emulator) | `patrol test` (tests in `patrol_test/`; needs `patrol_cli` on PATH via `%LOCALAPPDATA%\Pub\Cache\bin`, `ANDROID_HOME` set, and `PATROL_ANALYTICS_ENABLED=false`) |
| Codegen (drift) | `dart run build_runner build --delete-conflicting-outputs` |
| Format | `dart format .` |

## Workflow (every feature)
1. **Spec** → `spec.md` with testable acceptance criteria. Ask when unclear; don't guess.
2. **Plan + tasks** → each task names the failing test that proves it.
3. **TDD**: write the test, run it, **watch it fail for the right reason**, write the minimum code, run it green, refactor. One task per commit.
4. Branch per spec: `feat/NNN-short-name`. Never commit to `main` directly.
5. **Cross-review**: the agent that did *not* write the code reviews the diff and runs the full suite.
6. Tick `ROADMAP.md`. Add an ADR if you made a design decision.

## Definition of Done
- Acceptance criteria in `spec.md` all covered by passing tests.
- `dart analyze` clean, `flutter test` green, `./gradlew test` green if native code changed.
- No new network calls, analytics SDKs or runtime LLM calls.
- Docs/ROADMAP updated.

## Rules (never)
- Never put Flutter or platform imports in `lib/domain/`.
- Never let the native bridge hold business logic. It reports facts (foreground app, call state, DND) and Dart decides.
- Never persist or transmit foreground-app data off-device.
- Never request permissions up front. Request progressively with an explanation screen.
- Never make the overlay focusable or leave it up longer than 12 s.
- Never skip or delete a failing test to get green. Fix the cause or ask.
- Never add a dependency without noting why in the plan. Prefer Flutter/Android built-ins.
- Don't edit generated files (`*.g.dart`).

## Required UI structure (course grading)
Keep these widget hierarchies recognisable in code: speech bubble `Container -> Row -> (Text, Button)`; app shell `MyApp -> MaterialApp -> MyHomePage -> Scaffold`; quick-reminder bar `Container -> Row -> Columns -> (Icon, Container -> Text)`.

## Freedom within your role
Any approach is approved if it (1) helps complete the app, (2) aligns with the project proposal (`docs/PRD.md`, `docs/ARCHITECTURE.md`, this file and the constitution), and (3) stays inside your own role and folders. You choose how to build your part. Only a change to a written rule (for example Flutter code in `lib/domain/`, network access, or decisions in Kotlin) needs a short ADR in `docs/adr/` and the lead's approval first. Work that crosses into another role's folders needs that person's agreement.

## Team and ownership
5 members, roles **locked**: 3 developers + 2 assets members. Each member has a role file in `docs/roles/` (start at `docs/roles/README.md`) with their description, checkpoints and AI instructions. **If you are an agent, ask which role the user has, read that role file, and follow its "AI instructions".**

| Role | File | Owns |
|---|---|---|
| Dev 1: Native + Overlay | `docs/roles/dev1-native-overlay.md` | `android/`, `lib/platform/`, ADRs |
| Dev 2: Ideator + Brain + Scheduler | `docs/roles/dev2-brain-scheduler.md` | `lib/domain/` |
| Dev 3: Data + Features | `docs/roles/dev3-data-features.md` | `lib/data/`, view-models |
| Assets 1: Screens | `docs/roles/assets1-screens.md` | screens and widgets in `lib/ui/` |
| Assets 2: Art + Product | `docs/roles/assets2-art-product.md` | `assets/`, speech bubble, docs and slides |

Stay in your own folders. Only Dev 1 edits `android/` and `AndroidManifest.xml`.

**Dev 2 is the team's ideator.** AI use is not restricted for this role: the agent may brainstorm, draft, write tests and code. The ideas and behaviour decisions are Dev 2's, so the agent should offer options on anything that shapes OJO's behaviour and record Dev 2's choice in `docs/roles/dev2-notes.md`. See `docs/roles/dev2-brain-scheduler.md`.
