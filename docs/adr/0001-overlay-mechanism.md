# ADR-0001: Overlay mechanism

- **Status:** Accepted (spike done 2026-11-21)
- **Date:** 2026-11-20
- **Deciders:** Karl (lead) + team

## Context
OJO must render in a translucent, non-focusable window over *other* apps (`SYSTEM_ALERT_WINDOW`, `TYPE_APPLICATION_OVERLAY`, `FLAG_NOT_FOCUSABLE`). Flutter UI is ~90% of the app, and the course grades Flutter widget hierarchies, so the bubble should ideally be Flutter widgets.

## Options
1. **Second FlutterEngine in an overlay window** (the approach used by packages like `flutter_overlay_window`). Pros: bubble is Flutter widgets (satisfies the lecture schema). Cons: extra engine = more RAM; engine startup latency; package maintenance risk.
2. **Native Kotlin View for the overlay** (bridge draws it). Pros: light, fast, fully controlled flags. Cons: bubble is not Flutter widgets, which weakens the "Container → Row → (Text, Button)" requirement; more Kotlin than the 10% budget.
3. **Hybrid:** native window hosting a `FlutterView`/cached engine started only when needed.

## Decision
**Option 3 (hybrid).** A native `WindowManager` window (`TYPE_APPLICATION_OVERLAY`, `FLAG_NOT_FOCUSABLE`, translucent, bottom corner) hosts a `FlutterView` backed by a **second `FlutterEngine` that is created only when a nudge appears and destroyed when it retracts**. The engine runs a dedicated Dart entrypoint (`overlayMain`, marked `@pragma('vm:entry-point')`), so the speech bubble stays real Flutter widgets (`Container -> Row -> (Text, Button)`). No third-party package is needed, only the Flutter embedding APIs.

Option 1 (long-lived second engine) is rejected because the RAM cost would be paid all day. Option 2 (pure native view) is rejected because the bubble would not be Flutter widgets, which weakens the graded widget requirement; it remains the fallback if the hybrid proves unreliable on other devices.

## Spike results
Device: TECNO CL8, Android 15 (physical). Overlay shown over the Settings app. Spike code: branch `spike/adr-0001-overlay` (throwaway, not merged).

| Measure | Option 2: native view | Option 3: hybrid, debug build | Option 3: hybrid, **release build** |
|---|---|---|---|
| Time to add the window | 20 ms | 172 ms | **18 ms** |
| Time to first Flutter frame | n/a | 889 ms | **182 ms** |
| App RAM (PSS), main UI only | n/a | 256 MB | 88 MB |
| App RAM (PSS), overlay showing | about unchanged | 357 MB (+102 MB) | **124 MB (+36 MB)** |
| App RAM (PSS), after retract + engine destroyed | n/a | 282 MB | **95 MB (+6 MB)** |
| Foreground app kept focus | yes | yes | not re-checked (same window flags) |
| Retracted after 10 s | yes (log) | yes (log) | yes (log) |

Visual check: screenshots over Settings show a translucent rounded bubble in the bottom-left corner with Flutter-rendered text and button, while Settings stays the focused window.

## Consequences
- Spec 005 builds the hybrid: a Kotlin helper owns the window and engine lifecycle; the Dart `overlayMain` entrypoint renders the speech bubble (built by Assets 2) from an `OverlayRequest`.
- The engine must be destroyed on retract. A leaked engine would defeat the RAM decision, so a test or log check is part of spec 005.
- The overlay must still retract within 8-12 s (spike used 10 s) and never take focus.
- A foreground service will probably be needed so the process stays alive when the app is closed. Not tested in the spike; decide in spec 005.

## Limits of this spike (re-check in spec 005)
- One device, one run per row. Other Android versions and manufacturers (overlay permission behaviour differs) are untested.
- Tapping the button inside the overlay, and any interaction while another app is focused, were not tested.
- The overlay was triggered while the app process was already alive. Starting it from a cold process (no Activity) needs `FlutterLoader` initialisation, which the spike code included but did not exercise from a service.
- The permission was granted through `adb appops`, not through the in-app progressive flow (spec 009).

## Update 2026-12-09: the real peek matches the Settings preview
The window is no longer a 340 x 132 dp strip 16 dp from the side and 64 dp from the bottom. It is **272 x 204 dp, flush to the screen corner** (`x = 0, y = 0`, bottom + start/end gravity), and the overlay Dart UI draws the same `PeekComposition` as the Settings preview: OJO peeks in from the very corner, cropped by the screen edges, with his bubble above and inward from him. Flags are unchanged (`FLAG_NOT_FOCUSABLE | FLAG_NOT_TOUCH_MODAL`, `TYPE_APPLICATION_OVERLAY`, translucent). The window does not ask to draw over the system bars, so with the 3-button bar OJO peeks from just above it. The size lives in `OverlayGeometry.kt` and `PeekComposition.width/height` (keep them equal). Timing is `lib/overlay/peek_timeline.dart`; each bubble's retract time is the user's setting (`retractSeconds` in the request, clamped to 8-12 s by `OverlayLifecycle`).
