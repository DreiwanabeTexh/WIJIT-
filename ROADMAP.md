# ROADMAP

Agents: the first unchecked item in the **current milestone** is "what's next". Tick items when their Definition of Done (see AGENTS.md) is met. Owners are Dev 1/2/3 and Assets 1/2; see `docs/roles/`.

**Status legend:** `[ ]` todo · `[~]` in progress · `[x]` done

## Milestone 0: Foundations *(current)*
- [x] Project scaffolding: `flutter create` ✓, drift ✓, patrol ✓ (Gradle runner + `patrol_test/app_smoke_test.dart` and `overlay_test.dart`; emulator run verified 2026-11-21, see docs/SETUP.md), Kotlin channel stub, local check script (`tool/check.ps1` / `tool/check.sh`), CI on every PR
- [x] Spec Kit initialised (Claude + Codex) and agent skills installed
- [x] Constitution confirmed by lead (v1.0)
- [x] ADR-0001 overlay mechanism decided (hybrid; see `docs/adr/0001-overlay-mechanism.md`)
- [x] Role split + owners assigned (3 devs + 2 assets; see `docs/roles/`)

## Milestone 1: Core Engine (PDF Phase 1)
- [x] 001 drift data model (reminders, notes, timers, meds, events, queue, quiet apps) — all Dev 3 checkpoints done; real repositories wired into `main()` and `backgroundMain()`, restart survival verified on a phone (see `specs/001-data-model/verification.md`)
- [x] 004 `context_gate` native bridge: contract + fake + Kotlin impl (call and fullscreen-video checks still unverified on device; see specs/004-context-gate/verification.md)
- [x] 005 corner overlay engine: spawns, non-focusable, auto-retract 8–12 s (works while the app process is alive; app fully closed needs a foreground service, see specs/005-overlay-engine/verification.md)
- [ ] 007 Sanctuary hub UI shell (`MyApp → MaterialApp → MyHomePage → Scaffold`)
- **Exit:** tapping a debug button spawns OJO over another app and it retracts on its own.

## Milestone 2: Logic and Gaming Gate (PDF Phase 2)
- [ ] 002 reminder scheduler (soft vs hard)
- [ ] 003 OJO FSM + dialogue selection (pure Dart)
- [ ] 006 deferred queue (suppressed soft nudges resurface later)
- [ ] Suppression verified for: game, fullscreen video, call, DND
- **Exit:** zero soft nudges during a game session in manual + Patrol test; queue shows them afterwards.

## Milestone 3: Feature completeness
- [~] 008 notes / alarm / timer / meds / events (birthdays) — Dev 3 feature logic + Spec 012 alarm sync done; Assets 1 screens pending
- [x] 009 progressive permission onboarding (`SYSTEM_ALERT_WINDOW`, `PACKAGE_USAGE_STATS`) (minimal screens built by Dev 1; Assets 1 may restyle)
- [ ] Quick-reminder bar (`Container → Row → Columns → (Icon, Container → Text)`)

## Milestone 4: Closed Campus Beta (PDF Phase 3)
- [ ] Release APK build
- [ ] Feedback form: pop-up timing, interaction rate, non-intrusiveness
- [ ] Fixes from beta

## Milestone 5: Final Defense (PDF Phase 4)
- [ ] Demo script + rehearsed flow
- [ ] Slides tying to class schemas, SDG 3, privacy
- [ ] Freeze, final APK

## Spec index
| ID | Name | Depends on | Owner | Status |
|---|---|---|---|---|
| 001 | drift data model | none | Dev 3 | in progress (CP1-3 & CP6 done; CP5 device check pending) |
| 002 | reminder scheduler | 001 | Dev 2 | todo |
| 003 | OJO FSM + dialogue | none | Dev 2 | todo |
| 004 | context_gate bridge | none | Dev 1 | done |
| 005 | overlay engine | 004, ADR-0001 | Dev 1 | done |
| 006 | deferred queue | 001, 002, 004 | Dev 2 | todo |
| 007 | Sanctuary hub UI | 001 | Assets 1 | todo |
| 008 | notes/alarm/timer/meds/events | 001, 002 | Dev 3 (logic) + Assets 1 (screens) | in progress (Dev 3 logic done) |
| 009 | permission onboarding | 004, 005 | Dev 1 (logic) + Assets 1 (screens) | done (minimal screens) |
| 010 | speech bubble + OJO art | none | Assets 2 | todo |
| 011 | background service (OJO keeps watch with the app closed) | 004, 005 | Dev 1 | done |
| 012 | alarms ring with the app closed + background mode after reboot | 004, 011 | Dev 1 | done |
| 013 | installed apps list for Quiet Apps (native method + contract) | 004 | Dev 1 (screen: Assets 1, storage: Dev 3, rule: Dev 2) | done |
