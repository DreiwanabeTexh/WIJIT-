# Project progress

Generated 2026-11-23 by `dart run tool/progress.dart` from the checkpoint ticks in `docs/roles/*.md` and from `ROADMAP.md` **on the current branch** (normally `main`). Work that is not merged yet is listed under "Unmerged branches". Do not edit by hand.

**All roles: 11 of 30 checkpoints done** ███████░░░░░░░░░░░░░

## By role

| Role | Progress | Done | Next checkpoint |
|---|---|---|---|
| Assets 1: Screens | ░░░░░░░░░░ | 0/5 | 1. App shell + hub. |
| Assets 2: Art + Product | ░░░░░░░░░░ | 0/6 | 1. Pose list + names. |
| Dev 1: Native + Overlay | ██████████ | 6/6 | all done |
| Dev 2: Ideator + Brain + Scheduler | ░░░░░░░░░░ | 0/7 | 1. Ideas + state diagram. |
| Dev 3: Data + Features + View-models | ████████░░ | 5/6 | 5. Swap fakes for real. |

## Milestones

### Milestone 0: Foundations: 5/5

- ✅ Project scaffolding: `flutter create` ✓, drift ✓, patrol ✓ (Gradle runner + `pa…
- ✅ Spec Kit initialised (Claude + Codex) and agent skills installed
- ✅ Constitution confirmed by lead (v1.0)
- ✅ ADR-0001 overlay mechanism decided (hybrid; see `docs/adr/0001-overlay-mechanis…
- ✅ Role split + owners assigned (3 devs + 2 assets; see `docs/roles/`)

### Milestone 1: Core Engine (PDF Phase 1): 2/4

- 🟡 001 drift data model (reminders, notes, timers, meds, events, queue, quiet apps…
- ✅ 004 `context_gate` native bridge: contract + fake + Kotlin impl (call and fulls…
- ✅ 005 corner overlay engine: spawns, non-focusable, auto-retract 8–12 s (works wh…
- ⬜ 007 Sanctuary hub UI shell (`MyApp → MaterialApp → MyHomePage → Scaffold`)

### Milestone 2: Logic and Gaming Gate (PDF Phase 2): 0/4

- ⬜ 002 reminder scheduler (soft vs hard)
- ⬜ 003 OJO FSM + dialogue selection (pure Dart)
- ⬜ 006 deferred queue (suppressed soft nudges resurface later)
- ⬜ Suppression verified for: game, fullscreen video, call, DND

### Milestone 3: Feature completeness: 1/3

- 🟡 008 notes / alarm / timer / meds / events (birthdays) — Dev 3 feature logic + S…
- ✅ 009 progressive permission onboarding (`SYSTEM_ALERT_WINDOW`, `PACKAGE_USAGE_ST…
- ⬜ Quick-reminder bar (`Container → Row → Columns → (Icon, Container → Text)`)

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
| 001 | drift data model | Dev 3 | 🟡 in progress (CP1-3 & CP6 done; CP5 device check pending) |
| 002 | reminder scheduler | Dev 2 | ⬜ todo |
| 003 | OJO FSM + dialogue | Dev 2 | ⬜ todo |
| 004 | context_gate bridge | Dev 1 | ✅ done |
| 005 | overlay engine | Dev 1 | ✅ done |
| 006 | deferred queue | Dev 2 | ⬜ todo |
| 007 | Sanctuary hub UI | Assets 1 | ⬜ todo |
| 008 | notes/alarm/timer/meds/events | Dev 3 (logic) + Assets 1 (screens) | 🟡 in progress (Dev 3 logic done) |
| 009 | permission onboarding | Dev 1 (logic) + Assets 1 (screens) | ✅ done (minimal screens) |
| 010 | speech bubble + OJO art | Assets 2 | ⬜ todo |
| 011 | background service (OJO keeps watch with the app closed) | Dev 1 | ✅ done |
| 012 | alarms ring with the app closed + background mode after reboot | Dev 1 | ✅ done |
| 013 | installed apps list for Quiet Apps (native method + contract) | Dev 1 (screen: Assets 1, storage: Dev 3, rule: Dev 2) | ✅ done |

## Unmerged branches

No unmerged branches: everything pushed to GitHub is in `main`.
