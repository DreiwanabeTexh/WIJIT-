# Assets 2: Art + Product

**Assigned to:** Assets 2

## What this role is
Assets 2 makes OJO's art and poses, the app icon, and the speech bubble widget, which Dev 1 later hosts inside the overlay. You also build the beta feedback form and prepare the demo script and slides for the final defense.

**Problem to solve:** give OJO a consistent look, and prepare what the class and panel will see.

## Specs owned
OJO art and poses, the speech-bubble widget, the beta feedback form (Milestone 4), and the demo script + slides (Milestone 5).

## Folders
- You own: `assets/`, the speech bubble widget in `lib/ui/widgets/`, and slides and demo material in `docs/`.
- You own the `assets:` entries in `pubspec.yaml`. Change them in their own small commit.
- Do not edit `android/` or `lib/platform/` (Dev 1), `lib/domain/` (Dev 2), `lib/data/` (Dev 3).

## Graded widget hierarchy (course requirement)
Speech bubble: `Container -> Row -> (Text, Button)`. Keep it recognisable in code.

## Asset naming (proposed; confirm with Dev 2 in checkpoint 1)
Poses go in `assets/ojo/` as `ojo_<pose>.png`, for example `ojo_idle.png`, `ojo_peek.png`, `ojo_talk.png`. The final pose list comes from Dev 2's state diagram. Create **placeholder files with the final names first**, so developers can reference them now and you replace the files later without code changes.

## AI instructions
- Read `CONTRIBUTING.md` first.
- The speech bubble takes **only data**: text, a button label and a callback. It must not depend on the database, the overlay, or the FSM.
- It must fit inside the overlay: small, translucent, and readable over any app.
- The beta form must collect only: pop-up timing, interaction rate and non-intrusiveness. No analytics SDKs and no network calls in the app itself (use an external form link if needed).
- Slides should cover the class schemas, SDG 3 and the privacy approach.
- Write a widget test for the speech bubble.

## First step (do this before coding)
Art and the demo need no spec. For the speech bubble, write one:
```
/speckit-specify Spec 010: speech bubble widget with hierarchy Container -> Row -> (Text, Button), taking only text, a button label and a callback, small and readable over any app, plus OJO pose art under assets/ojo/. Use feature number 010 and short name speech-bubble.
```
**Spec numbers must match `ROADMAP.md`.** Spec Kit auto-numbers specs, and parallel branches would all become `001`. Always tell it the number explicitly (for example "use feature number 004 and short name context-gate"; the script supports `-Number`).

## Checkpoints
*Status 2026-12-08: checkpoints 1–4 are done (pose keys agreed with Dev 2, speech bubble in #35, final OJO art in #37). Still open: 5 (beta feedback form) and 6 (demo script + slides).*
- [x] **1. Pose list + names.** Agree the pose keys and file names with Dev 2. Commit placeholder images under those names and the `assets:` entry. *Done when:* the placeholders are in the repo and Dev 1 and Assets 1 can use them.
- [x] **2. Speech bubble widget.** `Container -> Row -> (Text, Button)` taking text, button label and callback. *Done when:* a widget test checks the hierarchy and the callback, and Dev 1 can embed it.
- [x] **3. First art set.** OJO poses and the app icon in the agreed sizes. *Done when:* the real files replace the placeholders and the app still builds.
- [x] **4. Final art.** Polish, consistent style, translucent-friendly. *Done when:* the team signs off.
- [ ] **5. Beta feedback form.** Form for the closed campus beta, plus a plan for APK distribution and collecting responses. *Done when:* the form is ready and linked in `docs/`.
- [ ] **6. Demo script + slides.** A rehearsed flow and slides tying to the class schemas, SDG 3 and privacy. *Done when:* a full run-through has been rehearsed with the team.

## Hand-offs
- From Dev 2: the pose list (checkpoint 1).
- To Dev 1: the speech bubble and art for the overlay.
- To Assets 1: art for the in-app screens.

## Provisional art already exists (added by Dev 1, so you can see the app now)
`assets/ojo/` has six placeholder poses (`ojo_idle`, `ojo_peek`, `ojo_talk`, `ojo_happy`, `ojo_sleepy`, `ojo_shh`) and the `assets:` entry is already in `pubspec.yaml`. The overlay shows OJO beside the bubble using them. **Replace the PNGs under the same names** (format and notes in `assets/ojo/README.md`) and the launcher icons in `android/app/src/main/res/mipmap-*/`; no code change is needed. Dev 2 still confirms the final pose list; add or rename poses together with her.
