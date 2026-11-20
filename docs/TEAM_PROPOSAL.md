# WIJIT: Proposed 5-person split

> **STATUS: PROPOSAL, NOT APPROVED.** Drafted by Claude for Karl (lead) to react to. Names below are placeholders until the lead assigns them. Until approved, `AGENTS.md` still says "role split TBD": ask the lead before touching `platform/` or `android/`.

## How the split was chosen
1. **Cut along the architecture seams** (`ui/ domain/ data/ platform/ + Kotlin`), so each person mostly owns different folders and merge conflicts stay rare.
2. **Native is the riskiest work** (ADR-0001 is undecided, overlay + usage-stats are device-specific), so it gets two people, not one.
3. **The pure-Dart brain is the most testable work and the heart of the Milestone 2 exit**, so it gets its own owner.
4. **Everyone ships through fakes first.** Each interface gets a fake on day 1 (`FakeContextGate`, in-memory drift, `FakeClock`), so nobody blocks on someone else's native or data work.

## The five roles

| # | Role | Owns (specs) | Folders | Why this bundle |
|---|---|---|---|---|
| **1** | **Overlay + Integration Lead** (Karl) | ADR-0001 spike, **005** overlay engine, final wiring in `main.dart`, cross-review gate, release APK | `android/.../overlay`, `lib/platform/overlay*`, `ADR`s | Highest-risk, most visible piece. The lead already gates `android/` changes. |
| **2** | **Context Gate / Native Facts** | **004** `context_gate` (Dart interface + `FakeContextGate` + Kotlin impl), game-detection heuristic, **009** permission onboarding | `lib/platform/`, `android/.../contextgate`, `lib/ui/onboarding/` | Everything that reads Android facts (foreground app, call, DND, fullscreen) and asks permissions progressively. |
| **3** | **OJO Brain (pure Dart)** | **003** OJO FSM + dialogue, suppression policy, **006** deferred queue logic, Patrol suppression test | `lib/domain/` (fsm, suppression, dialogue, queue) | No Flutter or platform imports, all time via `Clock`. Owns the Milestone 2 exit: zero soft nudges during a game. |
| **4** | **Data + Scheduling** | **001** drift data model + repositories, **002** reminder scheduler (soft vs hard), **008 logic** (notes, alarm, timer, meds, events) | `lib/data/`, `lib/domain/scheduler/` | Persistence and "when is a reminder due". Includes the exact-alarm / foreground-service research for hard reminders on Android 13/14. |
| **5** | **Sanctuary UI + Product** | **007** Sanctuary hub, speech-bubble widget, quick-reminder bar, **008 screens**, OJO art/assets, beta feedback form, demo script + slides | `lib/ui/`, `assets/`, `docs/` for slides | Owns every graded widget hierarchy, plus Milestone 4/5 deliverables. |

### Graded UI schemas, mapped to owners
- Speech bubble `Container -> Row -> (Text, Button)`: built by **#5**, hosted inside the overlay by **#1**.
- App shell `MyApp -> MaterialApp -> MyHomePage -> Scaffold`: **#5**.
- Quick-reminder bar `Container -> Row -> Columns -> (Icon, Container -> Text)`: **#5**.

## Dependencies and parallelism
```
Start day 1, no blockers:  001 (#4)   003 (#3)   004 (#2)   ADR-0001 spike (#1)   007 shell (#5)
After 001:                 002 (#4)   006 (#3, needs 001+002+004)   008 (#4 + #5)
After 004 + ADR-0001:      005 (#1)   009 (#2, needs 005)
```
Critical path: **ADR-0001 spike → 005 → Milestone 1 exit.** Protect #1's time for this.

## Interfaces to freeze first (agree in the first week)
| Contract | Owner | Consumers |
|---|---|---|
| `ContextGate` + `ContextSnapshot` + `OverlayRequest` | #2 (with #1 for `OverlayRequest`) | #1, #3 |
| `ReminderRepository`, `DeferredQueueRepository` | #4 | #3, #5 |
| `OjoFsm` input/output types | #3 | #1, #5 |
| `Clock` (already exists in `lib/domain/clock.dart`) | all | all |

Once frozen, changes need a note in the spec and a heads-up to the consumers.

## Shared files (collision hot-spots)
`pubspec.yaml`, `lib/main.dart`, `android/app/build.gradle.kts`, `AndroidManifest.xml`, `ROADMAP.md`. Rule: small, separate commits; touch them in their own commit; rebase before pushing. Only #1 edits `AndroidManifest.xml` permissions (confirm with #2).

## Review pairing (cross-review rule: the agent/person who did not write it reviews)
`#1 ↔ #2` (native) · `#3 ↔ #4` (domain/data) · `#5` reviewed by `#1`, and reviews `#3`'s dialogue copy.

## Risks and the fallback
- **Overlay too heavy (ADR-0001):** fall back to the hybrid option. #1 decides after measuring.
- **Game detection unreliable:** curated package list + category, plus the user's Quiet Apps (#2 + #3).
- **Someone is overloaded:** #2 and #4 are the natural donors, since their first deliverables are small. #5 has the most non-code work (slides, beta form), so pull #2 in for the demo script if needed.

## Open questions for the lead
1. Does Karl want to own the overlay, or hand it off and take a pure integration/QA role?
2. Is Patrol E2E owned by #3 (suppression) and #1 (overlay), or one person for all E2E?
3. Who handles the closed beta logistics (APK distribution, feedback collection)? Proposed: #5.
