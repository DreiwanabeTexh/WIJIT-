# Data Model: Context Gate

All types are immutable, pure Dart, in `lib/platform/`. Nothing is persisted.

## ContextSnapshot
| Field | Type | Meaning |
|---|---|---|
| `foregroundPackage` | `String?` | app identifier in the foreground; `null` = unavailable |
| `isGameLikely` | `bool?` | system game category OR curated list; `null` = unavailable |
| `isFullscreenLandscapeVideo` | `bool?` | landscape display + media playing; `null` = unavailable |
| `isInCall` | `bool?` | call or app-based call active; `null` = unavailable |
| `isDnd` | `bool?` | interruption filter stricter than "all"; `null` = unavailable |

- `ContextSnapshot.unavailable()`: all five fields `null`.
- Value equality and `toString`. `fromMap` / `toMap` for the channel (`null` values stay `null`).
- Deliberately **no** `isBusy` getter: deciding what counts as busy is Dev 2's suppression policy (FR-005).

## OverlayCorner
`bottomLeft`, `bottomRight` (sent over the channel by name).

## OverlayRequest
| Field | Type |
|---|---|
| `pose` | `String` (pose key agreed between Dev 2 and Assets 2) |
| `text` | `String` |
| `actionLabel` | `String` |
| `corner` | `OverlayCorner` |

Value equality; `toMap` for the channel.

## ContextGate (interface)
| Method | Returns |
|---|---|
| `snapshot()` | `Future<ContextSnapshot>` |
| `hasOverlayPermission()` | `Future<bool>` |
| `hasUsageAccess()` | `Future<bool>` |
| `requestOverlayPermission()` | `Future<void>` (opens settings) |
| `requestUsageAccess()` | `Future<void>` (opens settings) |
| `showOverlay(OverlayRequest)` | `Future<void>` (real behaviour: spec 005) |
| `hideOverlay()` | `Future<void>` |

## FakeContextGate
Constructed with a script `List<ContextSnapshot>` and optional initial permission flags. `snapshot()` returns script entries in order and repeats the last one; an empty script returns `ContextSnapshot.unavailable()`. Records: `shownRequests`, `hideCount`, `overlayPermissionRequests`, `usageAccessRequests`, `snapshotCount`. Test helpers can flip the permission flags.
