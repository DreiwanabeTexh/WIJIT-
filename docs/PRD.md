# WIJIT: Product Requirements (PRD)

Source: `App Dev Final Project _ Master Docs.pdf` (Team KHABoRg). This file is the markdown source of truth for agents. If the PDF and this file disagree, ask the lead (Karl).

**One-liner:** WIJIT is a corner-peeking companion-pet reminder app. A mascot, **OJO**, gently peeks over active apps with contextual nudges instead of jarring full-screen alarms.

**Team:** Bool, Regina Annemarie I. · Bueno, Sebastian Miguel A. · De Castro, Aldred Laurenze C. · Fanoga, Haidie N. · Talagtag, Karl Andrei C. (lead)
**Context:** App Dev final project; academic panel (Sir Glenn); initial deployment at BatStateU (CICS).

## Problem
Users average 5–10 h/day of screen time and struggle with basic self-care and time awareness.
1. **Alarm bottleneck:** stock alarms and calendar alerts are cold and swiped away in under a second.
2. **Punitive friction:** Digital Wellbeing lockouts get "Ignore for today", then get turned off.
3. **Visibility gap:** habit trackers need the user to open them, so streaks die within days.

## Core pillars (functional requirements)
| ID | Pillar | Requirements |
|---|---|---|
| P-A | **Ephemeral corner-peeking overlay (Nudge Engine)** | OJO appears in a translucent window anchored bottom-left or bottom-right. Shows a contextual pose, a short speech bubble (e.g. "Had some water lately?"), and a one-tap micro-action pill (e.g. "In a bit"). Never steals focus from the underlying app. Auto-retracts after **8–12 s** if ignored. |
| P-B | **Full reminder spectrum (Core Logic)** | Deterministic system handling **soft wellness nudges** (water, stretch/stand-up, bedtime wind-down, doomscrolling/screen-time limits) and **hard schedule reminders** (alarms, medications, user events such as birthdays). |
| P-C | **Smart context suppression ("Gaming Gate")** | Native background check detects: mobile game in foreground, fullscreen landscape video, active call, Do-Not-Disturb. When busy, **soft** pop-ups are suppressed and **queued** for later. |
| P-D | **In-App Sanctuary (Management Hub)** | Flutter main app: interact with OJO, customise reminder intervals, view deferred reminders queued during gaming, manage built-in notes and timers, set the "Quiet Apps" blocklist. |

Feature checklist from the team's scratch notes: reminders (water, bedtime, stand-up/sitting too long, too much scrolling/screen time), notes, alarm, timer, meds, events/schedules (birthdays).

## Technical architecture (fixed by the proposal)
- **Flutter + Dart (~90%)**: all UI, MVVM state management, the deterministic **Finite State Machine (FSM)** for OJO's behaviour and dialogue selection.
- **Native Android bridge, Kotlin (~10%)**: MethodChannel `com.wijit/context_gate`; `UsageStatsManager` for game detection; overlay flags such as `FLAG_NOT_FOCUSABLE`.
- **Persistence**: 100% local SQLite via **drift**. **Zero background LLM** and no network, to save RAM and battery and keep data on device.

## Class-lecture UI schemas (graded: must be demonstrably implemented)
1. **Parent/Child (left slide):** the speech bubble uses `Container -> Row -> (Text, Button)` (prompt + snooze pill).
2. **Full app scaffold (middle slide):** Sanctuary uses `MyApp -> MaterialApp -> MyHomePage -> Scaffold`.
3. **Component sub-tree (right slide):** quick-reminder bar uses `Container -> Row -> Columns -> (Icon, Container -> Text)` for three pillars (Water, Stretch/Screen, Bedtime/Meds).

## Privacy and policy
- All contextual evaluation is local. **Foreground-app data never leaves the device.**
- Permissions requested **progressively** with clear explanations: `SYSTEM_ALERT_WINDOW` (overlay), `PACKAGE_USAGE_STATS` (gaming gate).
- Aligns with **SDG 3** (hydration, medication adherence, late-night doomscrolling).

## Roadmap (from the proposal)
1. **Core Engine**: Sanctuary UI + Kotlin bridge to spawn the ephemeral overlay.
2. **Logic + Gaming Gate**: deterministic FSM; test suppression against popular apps for zero interruptions during critical use.
3. **Closed Campus Beta**: APK to CICS peers; feedback on pop-up timing, interaction rate, non-intrusiveness.
4. **Final Defense**: present the finished utility.

## Success criteria
- Overlay never takes focus and retracts in 8–12 s.
- Zero soft nudges while a game, fullscreen video, call or DND is active; they are queued and surface later.
- Works fully offline; no foreground-app data persisted off-device.
- Panel-visible: bridge between UI/UX and systems-level OS integration.

## Out of scope (MVP)
iOS, cloud sync/accounts, any runtime LLM, hard lockouts of other apps.

## Open questions (resolve via specs or ADRs)
- Overlay mechanism: second Flutter engine vs native Kotlin view (see ADR-0001).
- Game-detection heuristic: package category vs curated list vs both.
- Exact-alarm and foreground-service behaviour on Android 13/14 for hard reminders.
