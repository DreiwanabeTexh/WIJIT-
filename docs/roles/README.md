# WIJIT team roles: start here

**Where does the team stand?** See [`docs/PROGRESS.md`](../PROGRESS.md): checkpoints per role, milestones, specs, and work that is pushed but not merged yet. Dev 1 regenerates it when merging (`dart run tool/progress.dart`); anyone can run it.

The team is **3 developers + 2 assets members**. Each role has its own file with a description, the problem it solves, a checkpoint list and instructions for your AI agent.

| Role | File | Problem it solves | Main folders |
|---|---|---|---|
| **Dev 1: Native + Overlay** | [dev1-native-overlay.md](dev1-native-overlay.md) | Show OJO over other apps without stealing focus; report the phone's facts correctly | `android/`, `lib/platform/` |
| **Dev 2: Ideator + Brain + Scheduler** | [dev2-brain-scheduler.md](dev2-brain-scheduler.md) | Decide when OJO speaks and when it stays quiet | `lib/domain/` |
| **Dev 3: Data + Features** | [dev3-data-features.md](dev3-data-features.md) | Store reminders locally; give the UI clean data | `lib/data/`, view-models |
| **Assets 1: Screens** | [assets1-screens.md](assets1-screens.md) | Build every in-app screen | `lib/ui/` |
| **Assets 2: Art + Product** | [assets2-art-product.md](assets2-art-product.md) | OJO's look, speech bubble, beta form, demo and slides | `assets/`, `docs/` |

## How to start (everyone)
1. Follow **[`docs/SETUP.md`](../SETUP.md)** to get your machine ready and pass every check in its "Verify" table.
2. Open **your role file** and read it fully, including its "First step" section (the ready-to-paste `/speckit-specify` prompts).
   - Spec numbers must match `ROADMAP.md` (Spec Kit auto-numbers otherwise, and parallel branches would all become `001`).
3. Make a branch for your first spec: `feat/NNN-short-name`. Never commit to `main`.
4. Start your AI agent in the repo. **It will first ask which role you are; answer with Dev 1, Dev 2, Dev 3, Assets 1 or Assets 2.** Then paste this prompt (change the role file name):

```
Read CONTRIBUTING.md and docs/roles/<my-role-file>.md. I am that role. Work on the first
unchecked checkpoint in my role file. Follow the "AI instructions" section of my role
file exactly. When a checkpoint's "Done when" is met, tick it in my role file and in
ROADMAP.md, then stop and tell me what to review.
```

## How the groups work in parallel
Nobody waits for anyone else. Everything is built against **fakes first**, then swapped for the real thing.

| Fake / placeholder | Provided by | Used by |
|---|---|---|
| `FakeContextGate` | Dev 1 | Dev 2 |
| In-memory repositories + fake view-models | Dev 3 | Dev 2, Assets 1 |
| `FakeClock` / `Clock` (exists: `lib/domain/clock.dart`) | all | all |
| Placeholder art under the final file names | Assets 2 | everyone |

Rule: when a real part is ready, it replaces the fake **without changing the interface**.

## Contracts to freeze in week 1
| Contract | Owner | Consumers |
|---|---|---|
| `ContextGate`, `ContextSnapshot`, `OverlayRequest` | Dev 1 | Dev 2 |
| Repository interfaces and one view-model per screen | Dev 3 | Dev 2, Assets 1, Assets 2 |
| OJO state list and pose keys | Dev 2 | Dev 1, Assets 2 |
| Asset file names and the speech-bubble inputs | Assets 2 | Dev 1, Assets 1 |

After a contract is frozen, changing it needs a note in the spec and a heads-up to everyone who uses it.

## Freedom within your role
You decide how to build your own part, as long as it completes the app, matches the project proposal (`docs/PRD.md`, `docs/ARCHITECTURE.md`, `CONTRIBUTING.md`) and stays inside your role and folders. Changing a written rule needs a short ADR and the lead's approval. Touching another role's folders needs that person's agreement.

## Shared rules
- One branch per spec. Write the test first and watch it fail.
- Review pairs: **Dev 1 ↔ Dev 2**, **Dev 3 reviews Assets 1 and Assets 2**, **Assets 1 ↔ Assets 2** read each other's UI pull requests. Dev 1 takes a final look at anything near the overlay.
- Shared files (`pubspec.yaml`, `lib/main.dart`, `AndroidManifest.xml`, `ROADMAP.md`): small separate commits, rebase before pushing. Only Dev 1 edits `AndroidManifest.xml`. Assets 2 owns the `assets:` entries in `pubspec.yaml`.
- Tick `ROADMAP.md` and your role file when a checkpoint is done.
- Full rules and Definition of Done: `CONTRIBUTING.md`.
