# WIJIT: Proposed 5-person split (3 developers + 2 UI/assets)

> **STATUS: PROPOSAL, NOT APPROVED.** Drafted by Claude for Karl (lead) to react to. Names below are placeholders until the lead assigns them. Until approved, `AGENTS.md` still says "role split TBD": ask the lead before touching `platform/` or `android/`.
>
> This replaces the earlier 5-developer draft. The team is 3 developers (native, brain, data) and 2 members who own UI and assets.

## How the split was chosen
1. **Cut along the architecture seams** (`ui/ domain/ data/ platform/ + Kotlin`), so each person mostly owns different folders and merge conflicts stay rare.
2. **Native is the riskiest work** (ADR-0001 is undecided, overlay + usage-stats are device-specific), so it goes to the lead, who also owns the critical path.
3. **The pure-Dart brain is the most testable work and the heart of the Milestone 2 exit**, so it gets its own owner.
4. **Dev 3 is the bridge between code and screens.** They publish view-models, so the UI members never touch the database directly.
5. **Everyone ships through fakes first.** Each interface gets a fake on day 1 (`FakeContextGate`, in-memory drift, `FakeClock`, fake view-models), so nobody blocks on someone else's work.

## The five roles

| # | Role | Owns (specs) | Folders | Why this bundle |
|---|---|---|---|---|
| **D1** | **Native + Overlay Lead** (Karl) | ADR-0001 spike, **005** overlay engine, **004** `context_gate` (interface + `FakeContextGate` + Kotlin impl), game-detection heuristic, **009** permission flow (logic), final wiring in `main.dart`, cross-review gate, release APK | `android/`, `lib/platform/`, `ADR`s | Everything that touches Android, in one skill set (Kotlin + platform). Highest-risk work and the critical path. |
| **D2** | **OJO Brain + Scheduler** | **003** OJO FSM + dialogue, suppression policy, **006** deferred queue logic, **002** reminder scheduler (soft vs hard), Patrol suppression test | `lib/domain/` | Pure Dart, no Flutter or platform imports, all time via `Clock`. Owns the Milestone 2 exit: zero soft nudges during a game. |
| **D3** | **Data + Features + View-models** | **001** drift data model + repositories, **008 logic** (notes, alarm, timer, meds, events), view-models for every screen, exact-alarm / foreground-service research for hard reminders on Android 13/14 | `lib/data/`, `lib/ui/**/*_view_model.dart` | Persistence plus the contract the UI consumes. Publishes fake view-models in week one so the UI members can start. |
| **U1** | **Screens** | **007** Sanctuary hub + app shell, **008 screens**, quick-reminder bar, **009** permission explanation screens | `lib/ui/` (screens, widgets) | Owns two of the three graded widget hierarchies and every in-app screen. |
| **U2** | **Assets + Product** | OJO art and poses, app icon, speech-bubble widget, beta feedback form, demo script + slides | `assets/`, `lib/ui/widgets/speech_bubble*`, `docs/` for slides | Owns the speech bubble (graded) and the Milestone 4/5 deliverables. |

### Graded UI schemas, mapped to owners
- Speech bubble `Container -> Row -> (Text, Button)`: built by **U2**, hosted inside the overlay by **D1**.
- App shell `MyApp -> MaterialApp -> MyHomePage -> Scaffold`: **U1**.
- Quick-reminder bar `Container -> Row -> Columns -> (Icon, Container -> Text)`: **U1**.

## Dependencies and parallelism
```
Start day 1, no blockers:  001 (D3)   003 (D2)   004 (D1)   ADR-0001 spike (D1)   007 shell (U1)   art + bubble (U2)
After 001:                 002 (D2)   006 (D2, needs 001+002+004)   008 (D3 logic + U1 screens)
After 004 + ADR-0001:      005 (D1)   009 (D1 logic + U1 screens, needs 005)
```
Critical path: **ADR-0001 spike → 005 → Milestone 1 exit.** Protect D1's time for this.

## Interfaces to freeze first (agree in the first week)
| Contract | Owner | Consumers |
|---|---|---|
| `ContextGate` + `ContextSnapshot` + `OverlayRequest` | D1 | D2 |
| `ReminderRepository`, `DeferredQueueRepository` | D3 | D2 |
| View-models (one per screen, with fakes) | D3 | U1, U2 |
| `OjoFsm` input/output types | D2 | D1, U2 (poses and dialogue) |
| `Clock` (already exists in `lib/domain/clock.dart`) | all | all |

Once frozen, changes need a note in the spec and a heads-up to the consumers.

## Shared files (collision hot-spots)
`pubspec.yaml`, `lib/main.dart`, `android/app/build.gradle.kts`, `AndroidManifest.xml`, `ROADMAP.md`. Rule: small, separate commits; touch them in their own commit; rebase before pushing. Only D1 edits `AndroidManifest.xml` permissions. Assets and `pubspec.yaml` asset entries: U2 owns, in their own commit.

## Review pairing (cross-review rule: the agent/person who did not write it reviews)
`D1 ↔ D2` (platform vs domain) · `D3` reviews `U1` and `U2` (they consume D3's view-models) · `D1` gives a final look at anything near the overlay, including the speech bubble · `U1 ↔ U2` read each other's UI pull requests.

## Risks and the fallback
- **D1 is overloaded** (overlay + context gate + permissions): move the permission flow logic to D3, or the game-detection heuristic to D2.
- **Overlay too heavy (ADR-0001):** fall back to the hybrid option. D1 decides after measuring.
- **Game detection unreliable:** curated package list + category, plus the user's Quiet Apps (D1 + D2).
- **UI blocked on view-models:** D3 ships fake view-models in week one, before the real data layer exists.
- **D2 has spare time early:** their first deliverables are small, so they can take extra tasks from D1 or D3.

## Open questions for the lead
1. Does Karl want to own the overlay, or hand it off and take a pure integration/QA role?
2. Is Patrol E2E owned by D2 (suppression) and D1 (overlay), or one person for all E2E?
3. Who handles the closed beta logistics (APK distribution, feedback collection)? Proposed: U2.
