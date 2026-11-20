# ADR-0001: Overlay mechanism

- **Status:** Proposed (needs a spike before acceptance)
- **Date:** 2026-11-20
- **Deciders:** Karl (lead) + team

## Context
OJO must render in a translucent, non-focusable window over *other* apps (`SYSTEM_ALERT_WINDOW`, `TYPE_APPLICATION_OVERLAY`, `FLAG_NOT_FOCUSABLE`). Flutter UI is ~90% of the app, and the course grades Flutter widget hierarchies, so the bubble should ideally be Flutter widgets.

## Options
1. **Second FlutterEngine in an overlay window** (the approach used by packages like `flutter_overlay_window`). Pros: bubble is Flutter widgets (satisfies the lecture schema). Cons: extra engine = more RAM; engine startup latency; package maintenance risk.
2. **Native Kotlin View for the overlay** (bridge draws it). Pros: light, fast, fully controlled flags. Cons: bubble is not Flutter widgets, which weakens the "Container → Row → (Text, Button)" requirement; more Kotlin than the 10% budget.
3. **Hybrid:** native window hosting a `FlutterView`/cached engine started only when needed.

## Decision
*Pending.* Spike plan: build the smallest working demo of option 1 and measure RAM, first-frame time and focus behaviour on a real device. Fall back to 3 if too heavy.

## Consequences
Blocks spec 005 and milestone 1 exit. Record measurements here when decided.
