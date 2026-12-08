# Project progress

Generated 2026-12-08 by `dart run tool/progress.dart` from the checkpoint ticks in `docs/roles/*.md` and from `ROADMAP.md` **on the current branch** (normally `main`). Work that is not merged yet is listed under "Unmerged branches". Do not edit by hand.

**All roles: 28 of 30 checkpoints done** ███████████████████░

## By role

| Role | Progress | Done | Next checkpoint |
|---|---|---|---|
| Assets 1: Screens | ██████████ | 5/5 | all done |
| Assets 2: Art + Product | ███████░░░ | 4/6 | 5. Beta feedback form. |
| Dev 1: Native + Overlay | ██████████ | 6/6 | all done |
| Dev 2: Ideator + Brain + Scheduler | ██████████ | 7/7 | all done |
| Dev 3: Data + Features + View-models | ██████████ | 6/6 | all done |

## Milestones

### Milestone 0: Foundations: 5/5

- ✅ Project scaffolding: `flutter create` ✓, drift ✓, patrol ✓ (Gradle runner + `pa…
- ✅ Spec Kit initialised (Claude + Codex) and agent skills installed
- ✅ Constitution confirmed by lead (v1.0)
- ✅ ADR-0001 overlay mechanism decided (hybrid; see `docs/adr/0001-overlay-mechanis…
- ✅ Role split + owners assigned (3 devs + 2 assets; see `docs/roles/`)

### Milestone 1: Core Engine (PDF Phase 1): 4/4

- ✅ 001 drift data model (reminders, notes, timers, meds, events, queue, quiet apps…
- ✅ 004 `context_gate` native bridge: contract + fake + Kotlin impl (call and fulls…
- ✅ 005 corner overlay engine: spawns, non-focusable, auto-retract 8–12 s (works wh…
- ✅ 007 Sanctuary hub UI shell (`MyApp → MaterialApp → MyHomePage → Scaffold`) — Fi…

### Milestone 2: Logic and Gaming Gate (PDF Phase 2): 5/5

- ✅ 002 reminder scheduler (soft vs hard)
- ✅ 003 OJO FSM + dialogue selection (pure Dart)
- ✅ 006 deferred queue (suppressed soft nudges resurface later)
- ✅ Suppression verified for: game, fullscreen video, call, DND *(all four on the t…
- ✅ **Exit:** zero soft nudges during a game session in manual + Patrol test; queue…

### Milestone 3: Feature completeness: 3/3

- ✅ 008 notes / alarm / timer / meds / events (birthdays) — Dev 3 feature logic + S…
- ✅ 009 progressive permission onboarding (`SYSTEM_ALERT_WINDOW`, `PACKAGE_USAGE_ST…
- ✅ Quick-reminder bar (`Container → Row → Columns → (Icon, Container → Text)`) (#3…

### Milestone 4: Closed Campus Beta (PDF Phase 3): 0/3

- ⬜ Release APK build
- ⬜ Feedback form: pop-up timing, interaction rate, non-intrusiveness
- ⬜ Fixes from beta

### Milestone 5: Final Defense (PDF Phase 4): 0/3

- ⬜ Demo script + rehearsed flow
- ⬜ Slides tying to class schemas, SDG 3, privacy
- ⬜ Freeze, final APK

## Specs

| ID | Name | Owner | Status |
|---|---|---|---|
| 001 | drift data model | Dev 3 | ✅ done |
| 002 | reminder scheduler | Dev 2 | ✅ done |
| 003 | OJO FSM + dialogue | Dev 2 | ✅ done |
| 004 | context_gate bridge | Dev 1 | ✅ done |
| 005 | overlay engine | Dev 1 | ✅ done |
| 006 | deferred queue | Dev 2 | ✅ done |
| 007 | Sanctuary hub UI | Assets 1 (design) + Dev 1 (build, #35) | ✅ done |
| 008 | notes/alarm/timer/meds/events | Dev 3 (logic) + Assets 1 (screens) | ✅ done |
| 009 | permission onboarding | Dev 1 (logic) + Assets 1 (screens) | ✅ done |
| 010 | speech bubble + OJO art | Assets 2 | ✅ done (bubble #35, final art #37) |
| 011 | background service (OJO keeps watch with the app closed) | Dev 1 | ✅ done |
| 012 | alarms ring with the app closed + background mode after reboot | Dev 1 | ✅ done |
| 013 | installed apps list for Quiet Apps (native method + contract) | Dev 1 (screen: Assets 1, storage: Dev 3, rule: Dev 2) | ✅ done |

## Unmerged branches

Work pushed to GitHub that is not in `main` yet (waiting for a pull request or a merge):

- `origin/docs/dev2-next-tasks`: 1 commit, last on 2026-12-08
- `origin/docs/milestone2-exit`: 1 commit, last on 2026-12-08
- `origin/docs/suppression-verified`: 1 commit, last on 2026-12-08
- `origin/feat/002-screen-time`: 6 commits, last on 2026-12-08
- `origin/feat/005-ojo-peeks-from-edge`: 1 commit, last on 2026-12-08
- `origin/feat/006-milestone-exit`: 2 commits, last on 2026-12-08
- `origin/feat/006-user-line`: 2 commits, last on 2026-12-08
- `origin/feat/006-user-settings`: 6 commits, last on 2026-12-08
- `origin/feat/006-wire-user-settings`: 1 commit, last on 2026-12-08
- `origin/feat/011-autostart-note`: 1 commit, last on 2026-12-08
- `origin/feat/011-onboarding-keep-running`: 1 commit, last on 2026-12-08
- `origin/fix/editor-custom-interval-and-onboarding-picks`: 1 commit, last on 2026-12-08
- `origin/test/patrol-game-gate`: 1 commit, last on 2026-12-08
