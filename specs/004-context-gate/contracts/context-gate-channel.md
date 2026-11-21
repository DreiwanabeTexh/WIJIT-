# Contract: MethodChannel `com.wijit/context_gate`

**Status: frozen 2026-11-21 (Dev 2 to confirm they can build against it).** After that, changes need a note in this file and a heads-up to Dev 2 and anyone using the gate.

| Method | Arguments | Result |
|---|---|---|
| `snapshot` | none | map with keys `foregroundPackage` (string or null), `isGameLikely`, `isFullscreenLandscapeVideo`, `isInCall`, `isDnd` (bool or null) |
| `hasOverlayPermission` | none | bool |
| `hasUsageAccess` | none | bool |
| `requestOverlayPermission` | none | null (opens system settings) |
| `requestUsageAccess` | none | null (opens system settings) |
| `showOverlay` | map: `pose` (string), `text` (string), `actionLabel` (string), `corner` (`bottomLeft` or `bottomRight`) | null; **not implemented in spec 004** (native answers "not implemented"; real behaviour in spec 005) |
| `hideOverlay` | none | null; same note as `showOverlay` |

## Additions in spec 005 (additive; announced to Dev 2)
- `showOverlay` is now real: it shows one bubble. With the overlay permission off it fails with error code `no_overlay_permission` and shows nothing. Any other failure uses code `overlay_failed`.
- `hideOverlay` removes the bubble and sends no event.
- New native-to-Dart call `overlayEvent` with the argument `actionTapped` or `retracted` (exactly one per bubble that ends by tap or by timeout). In Dart this is `ContextGate.overlayEvents` (`Stream<OverlayEvent>`); `FakeContextGate.emitOverlayEvent` simulates it. Unknown names are ignored.
- A bubble always leaves within 8 to 12 s (default 10 s).

## Additions in specs 009/011 (additive; announce to Dev 2)
- `hasNotificationPermission` (bool) and `requestNotificationPermission` (opens the app's notification settings). Dart: `ContextGate.hasNotificationPermission()` / `requestNotificationPermission()`.
- `startBackground`, `stopBackground`, `isBackgroundRunning`: opt-in foreground service that keeps a headless Dart engine alive (`backgroundMain` in `lib/background/background_entrypoint.dart`). **Dev 2's scheduler and OJO state machine plug in there.** Starting twice is safe. `startBackground` also accepts an optional `demoNudgeInSeconds` argument on the raw channel for development only; the app never sends it.
- Several Dart engines (the app screen, the background service) may register the same channel; there is one shared bubble, and bubble events go to every registered side.

Rules:
- Native reports facts only. No suppression decisions cross this channel.
- A fact that cannot be determined is sent as `null`, never as `false`.
- Native never requests a permission by itself; it opens settings only when `request*` is called.
- Foreground-app data is never stored or sent off the device.
