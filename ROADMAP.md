# ROADMAP

Agents: the first unchecked item in the **current milestone** is "what's next". Tick items when their Definition of Done (see AGENTS.md) is met. Owners are Dev 1/2/3 and Assets 1/2; see `docs/roles/`.

**Status legend:** `[ ]` todo · `[~]` in progress · `[x]` done

## Milestone 0: Foundations
- [x] Project scaffolding: `flutter create` ✓, drift ✓, patrol ✓ (Gradle runner + `patrol_test/app_smoke_test.dart` and `overlay_test.dart`; emulator run verified 2026-11-21, see docs/SETUP.md), Kotlin channel stub, local check script (`tool/check.ps1` / `tool/check.sh`), CI on every PR
- [x] Spec Kit initialised (Claude + Codex) and agent skills installed
- [x] Constitution confirmed by lead (v1.0)
- [x] ADR-0001 overlay mechanism decided (hybrid; see `docs/adr/0001-overlay-mechanism.md`)
- [x] Role split + owners assigned (3 devs + 2 assets; see `docs/roles/`)

## Milestone 1: Core Engine (PDF Phase 1)
- [x] 001 drift data model (reminders, notes, timers, meds, events, queue, quiet apps) — all Dev 3 checkpoints done; real repositories wired into `main()` and `backgroundMain()`, restart survival verified on a phone (see `specs/001-data-model/verification.md`)
- [x] 004 `context_gate` native bridge: contract + fake + Kotlin impl (call and fullscreen-video checks still unverified on device; see specs/004-context-gate/verification.md)
- [x] 005 corner overlay engine: spawns, non-focusable, auto-retract 8–12 s (works while the app process is alive; app fully closed needs a foreground service, see specs/005-overlay-engine/verification.md)
- [x] 007 Sanctuary hub UI shell (`MyApp → MaterialApp → MyHomePage → Scaffold`) — Figma design built in Flutter (#35), see `docs/UI_REPLICATION.md`
- **Exit:** tapping a debug button spawns OJO over another app and it retracts on its own.

## Milestone 2: Logic and Gaming Gate (PDF Phase 2)
- [x] 002 reminder scheduler (soft vs hard)
- [x] 003 OJO FSM + dialogue selection (pure Dart)
- [x] 006 deferred queue (suppressed soft nudges resurface later)
- [x] Suppression verified for: game, fullscreen video, call, DND *(all four on the test phone 2026-12-08: game, YouTube fullscreen landscape, a Messenger call, DND; each held the due nudge and OJO peeked after. See `specs/006-deferred-queue/verification.md`.)*
- [x] **Exit:** zero soft nudges during a game session in manual + Patrol test; queue shows them afterwards. *(Passed 2026-12-08: Patrol on the Pixel 8 emulator, manual on the test phone. See `specs/006-deferred-queue/verification.md`.)*

## Milestone 3: Feature completeness
- [x] 008 notes / alarm / timer / meds / events (birthdays) — Dev 3 feature logic + Spec 012 alarm sync; screens from the Figma design (#35)
- [x] 009 progressive permission onboarding (`SYSTEM_ALERT_WINDOW`, `PACKAGE_USAGE_STATS`) (explainers restyled to the Figma design in #35)
- [x] Quick-reminder bar (`Container → Row → Columns → (Icon, Container → Text)`) (#35)

## Milestone 4: Closed Campus Beta (PDF Phase 3)
- [x] Release APK build: signed arm64 beta APK, audited in `docs/PRIVACY_AUDIT.md` and verified on Android 16 hardware
- [ ] ~~Feedback form: pop-up timing, interaction rate, non-intrusiveness~~ *Skipped (2026-12-09, Dev 3): a few days of beta could not judge timing that only shows over weeks, so the time went to defense polish. Timing kept at the phone-tested defaults (Dev 2, D33–D37).*
- [x] Fixes from beta → done as the defense polish instead (#59, #60, #61, #62): Drawer + FAB + 4-tab bar, the front-facing puppet OJO with props and faces, the real peek matching the Settings preview, Dev 2's motion-matched lines.

## Milestone 5: Final Defense (PDF Phase 4) *(current)*
- [ ] Demo script + rehearsed flow *(Assets 1 + Assets 2)*
- [ ] Slides tying to class schemas, SDG 3, privacy *(Assets 1 + Assets 2)*
- [x] Freeze, final APK — tagged `v1.0` at #64 (signed arm64 + armv7 release APKs, wjt launcher icon). Fresh-install run-through on the test phone 2026-12-09 (build 2022): onboarding with both permissions, a water nudge held during Roblox and queued ("Suppressed: Mobile game"), then a real peek over the launcher with the puppet OJO holding the cup.

## Experimental: OJO companion (after the freeze)
- [~] Spec 014 OJO chats: well-being checks, quotes, two-beat jokes, movie-night lines, screen-time
  facts and emotes, as a side-by-side "WIJIT exp" build (`--android-project-arg=wijitExp=true`).
  Presented at the defense only if solid by 2026-12-11; otherwise `v1.0` is presented. Lines and
  rules for Dev 2 to review (D38).
- [~] Spec 015 OJO stages: side-edge, upside-down top and bottom pop-up peeks, a sneaky
  hide-and-seek peek, and walk / run / trip walk-bys for chats (D39). Checked on the test phone
  2026-12-09 (build 2029).
- [~] Day-long device test fixes (2026-12-12):
  - reminders with no saved hours keep the 9 AM–9 PM the app shows (D41);
  - each line is said once before any repeats (D42);
  - more spots and walk-bys (D43).
- [~] Spec 016 OJO reads the room:
  - wind-down an hour before bedtime (D44);
  - in-bed stretches when the gravity reading says you are lying down (D45).
- [~] Christmas chats Dec 16–25, the first name in chats (D46), the nightly recap (D47), and
  Settings > Fill with sample data for demos. Checked on the emulator (build 2032).
- [~] Spec 017 OJO's heads-up: OJO peeks before events (their own lead), birthdays ("Today"),
  med doses (1 h) and alarms (30 min) (D48).

## Spec index
| ID | Name | Depends on | Owner | Status |
|---|---|---|---|---|
| 001 | drift data model | none | Dev 3 | done |
| 002 | reminder scheduler | 001 | Dev 2 | done |
| 003 | OJO FSM + dialogue | none | Dev 2 | done |
| 004 | context_gate bridge | none | Dev 1 | done |
| 005 | overlay engine | 004, ADR-0001 | Dev 1 | done |
| 006 | deferred queue | 001, 002, 004 | Dev 2 | done |
| 007 | Sanctuary hub UI | 001 | Assets 1 (design) + Dev 1 (build, #35) | done |
| 008 | notes/alarm/timer/meds/events | 001, 002 | Dev 3 (logic) + Assets 1 (screens) | done |
| 009 | permission onboarding | 004, 005 | Dev 1 (logic) + Assets 1 (screens) | done |
| 010 | speech bubble + OJO art | none | Assets 2 | done (bubble #35, final art #37) |
| 011 | background service (OJO keeps watch with the app closed) | 004, 005 | Dev 1 | done |
| 012 | alarms ring with the app closed + background mode after reboot | 004, 011 | Dev 1 | done |
| 013 | installed apps list for Quiet Apps (native method + contract) | 004 | Dev 1 (screen: Assets 1, storage: Dev 3, rule: Dev 2) | done |
| 014 | OJO companion chats (experimental) | 003, 004, 005 | Dev 3 (lines: Dev 2 to review) | in progress |
| 015 | OJO stages: spots, sneak, walk-bys (experimental) | 014, 005 | Dev 3 (as Dev 1 too) | in progress |
| 016 | OJO reads the room: wind-down, lying down (experimental) | 015, 004 | Dev 3 (as Dev 1 too) | in progress |
| 017 | OJO's heads-up before events, meds and alarms (experimental) | 008, 014 | Dev 3 | in progress |
| — | brain inputs: "screen on since" fact (D6) + read-only nudge settings (`lib/platform/nudge_settings.dart`) | 004, 007 | Dev 1 | done |
