# Dev 3: Data + Features + View-models

> **2026-12-08: you also take over Dev 1's role** (native, overlay, integration, reviews, release). Start with [`docs/HANDOFF.md`](../HANDOFF.md).

**Assigned to:** Dev 3

## What this role is
Dev 3 builds the local database and the logic behind notes, alarm, timer, meds and events. You also build the view-models that connect each screen to the data, so the UI members never touch the database directly. In week 1 you publish fake repositories and fake view-models so everyone else can start immediately.

**Problem to solve:** store reminders locally so they survive restarts, and give the UI clean data to work with.

## Specs owned
**001** drift data model + repositories, **008 logic** (notes, alarm, timer, meds, events), and a view-model for every screen.

## Folders
- You own: `lib/data/` and the view-model files in `lib/ui/` (`*_view_model.dart`), plus `test/data/`.
- Do not edit `android/`, `lib/platform/` (Dev 1), `lib/domain/` (Dev 2), or the screen widgets in `lib/ui/` (Assets 1).
- Never edit generated `*.g.dart` files.

## Contracts you provide
Repository interfaces (`ReminderRepository`, `DeferredQueueRepository`, and one per data type) and one view-model per screen, each with a fake. Dev 2 uses the repository interfaces. Assets 1 and Assets 2 use the view-models.

## AI instructions
- Read `CONTRIBUTING.md` and `docs/ARCHITECTURE.md` (Data model section) first.
- Data is 100% local. No network calls, no analytics, no cloud sync.
- Use drift with an in-memory database in tests. After changing tables run `dart run build_runner build --delete-conflicting-outputs`.
- Publish fakes **before** the real implementation, and keep the interface identical when swapping them.
- Follow the Spec Kit flow and write the failing test first. Note why for any new dependency in the plan.

## First step (do this before coding each spec)
```
/speckit-specify Spec 001: drift data model and repositories for reminders, reminder_instances, deferred_queue, notes, timers, meds, events, quiet_apps and settings, 100% local, with in-memory fakes for tests and one fake view-model per screen. Use feature number 001 and short name data-model. Source: docs/ARCHITECTURE.md (Data model).
```
```
/speckit-specify Spec 008 (logic): notes, alarm, timer, meds and events including birthdays: create, edit, delete and what is due. Use feature number 008 and short name features-logic. Depends on 001 and 002. Assets 1 builds the screens.
```
**Spec numbers must match `ROADMAP.md`.** Spec Kit auto-numbers specs, and parallel branches would all become `001`. Always tell it the number explicitly (for example "use feature number 004 and short name context-gate"; the script supports `-Number`).

## Checkpoints
- [x] **1. Fakes first (week 1).** Repository interfaces with in-memory fakes, plus a fake view-model for the hub, notes, alarm, timer, meds and events screens. *Done when:* Dev 2 and Assets 1 can build against them. Announce it to the team.
- [x] **2. drift schema.** Tables for `reminders`, `reminder_instances`, `deferred_queue`, `notes`, `timers`, `meds`, `events`, `quiet_apps`, `settings`, with repositories. *Done when:* repository tests pass on an in-memory DB.
- [x] **3. Real view-models.** Replace the fake data with the repositories for each screen. *Done when:* each view-model has tests and exposes the same interface as its fake.
- [x] **4. Feature logic (008).** Notes, alarm, timer, meds and events (including birthdays). *Done when:* tests cover create, edit, delete and "what is due".
- [x] **5. Swap fakes for real.** The app runs on the real repositories. *Done when:* data survives an app restart.
- [x] **6. Hard-reminder research.** Short note in `docs/` on exact alarms and foreground services for hard reminders on Android 13/14, with a recommendation. *Done when:* the note is committed and shared with Dev 1 and Dev 2.

**All six checkpoints are done.** Next tasks: [`dev3-next-steps.md`](dev3-next-steps.md).

## Hand-offs
- To Dev 2: repository interfaces (checkpoint 1) so the scheduler and queue can be built.
- To Assets 1: fake view-models (checkpoint 1), then the real ones (checkpoint 3).
- Dev 3 reviews Assets 1 and Assets 2 pull requests, since they use your view-models.
