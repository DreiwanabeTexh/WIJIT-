# Research: Context Gate

## 1. Representing "unavailable"
- **Decision**: every fact in `ContextSnapshot` is nullable. `null` means "could not be determined"; `false` means "determined: not busy".
- **Rationale**: FR-002 forbids guessing "not busy". Dart's null gives this with no extra types, and Dev 2's policy can handle it explicitly.
- **Alternatives**: a `Fact<T>` wrapper (more code for the same meaning); a separate `unavailable` set (easy to forget to check).

## 2. Foreground app without an Activity
- **Decision**: `UsageStatsManager.queryEvents` over the last 10 minutes; the latest `ACTIVITY_RESUMED` / `MOVE_TO_FOREGROUND` event without a later `ACTIVITY_PAUSED` / `MOVE_TO_BACKGROUND` for the same package is the foreground app. Needs the usage-access permission; without it, `foregroundPackage` and `isGameLikely` are `null`.
- **Rationale**: matches the proposal (`UsageStatsManager`), needs no Activity, no polling.
- **Alternatives**: AccessibilityService (heavier permission, privacy concerns); `ActivityManager.getRunningAppProcesses` (no longer reliable on modern Android).

## 3. Game detection
- **Decision**: `ApplicationInfo.category == CATEGORY_GAME` OR package in a small curated list (lead's decision, 2026-11-21). The list is a Kotlin constant; it will be extended after the campus beta.
- **Rationale**: category catches properly labelled games; the list catches games that are not labelled.

## 4. In a call
- **Decision**: `AudioManager.mode` is `MODE_IN_CALL` or `MODE_IN_COMMUNICATION` (covers ordinary calls and app-based calls). No permission needed.

## 5. Do Not Disturb
- **Decision**: `NotificationManager.currentInterruptionFilter` is not `INTERRUPTION_FILTER_ALL`. If it is `INTERRUPTION_FILTER_UNKNOWN`, report `null`. Readable without policy access.

## 6. Fullscreen landscape video
- **Decision (heuristic)**: the display is in landscape rotation AND media audio is playing (`AudioManager.isMusicActive`). Android gives no direct, permission-free "foreground app is showing fullscreen video" signal.
- **Known limit**: a landscape game with music also matches (acceptable: it is also suppressed as a game); a landscape app that is not fullscreen could match. Re-check during the Milestone 2 suppression tests. Accessibility-based detection was rejected for privacy and permission cost.

## 7. Permissions
- **Overlay**: `Settings.canDrawOverlays`; request opens `ACTION_MANAGE_OVERLAY_PERMISSION` for this package.
- **Usage access**: `AppOpsManager` check for `OPSTR_GET_USAGE_STATS`; request opens `ACTION_USAGE_ACCESS_SETTINGS`.
- Both requests start the settings screen with `FLAG_ACTIVITY_NEW_TASK` from the application context, so no Activity is required.

## 8. Failure handling in the Dart client
- **Decision**: if the channel call fails or the native side is missing (`PlatformException`, `MissingPluginException`), `snapshot()` returns an all-unavailable snapshot instead of throwing. Permission checks return `false`.
- **Rationale**: the app must never crash because of the gate (SC-004).
