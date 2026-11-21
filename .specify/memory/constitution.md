# WIJIT Constitution

Version 1.0 · Ratified 2026-11-20, confirmed by the lead 2026-11-21 · Applies to every spec, plan and task.

## I. Test-first (non-negotiable)
Every behaviour starts as a failing test. Write the test, run it, see it fail for the right reason, then write the minimum code to pass. No production code without a failing test that demanded it.

## II. Pure domain core
FSM, scheduler, suppression policy and dialogue selection live in `lib/domain/` as pure Dart with no Flutter or platform imports. Time comes from an injected `Clock`. Randomness (if any) is injected and seedable.

## III. Thin native bridge
Kotlin reports facts (foreground app, call, DND, fullscreen) and shows/hides the overlay. It contains no business rules. The bridge is consumed through a Dart interface that tests replace with a fake.

## IV. Local and private
No network access, analytics SDKs or runtime LLM calls. Foreground-app data is evaluated in memory and never persisted off-device. Data stays in the local drift database.

## V. Non-intrusive by construction
The overlay is never focusable, is translucent, anchors to a bottom corner, and auto-retracts after 8–12 s if ignored. Soft nudges are suppressed (and queued) while a game, fullscreen video, call or DND is active.

## VI. Progressive permissions
`SYSTEM_ALERT_WINDOW` and `PACKAGE_USAGE_STATS` are requested only when the feature needs them, after a plain-language explanation, and the app degrades gracefully if denied.

## VII. Simplicity and reuse
Prefer Flutter and Android built-ins and existing code over new code or new dependencies. Any new dependency needs a one-line justification in the plan.

## VIII. Course requirements are requirements
The three lecture widget hierarchies (bubble, app scaffold, quick-reminder bar) must stay recognisable in code.

## Governance
Amendments need an ADR and the lead's approval. Specs that conflict with this document must be changed, not this document, unless amended.
