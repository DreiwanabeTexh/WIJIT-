import 'context_snapshot.dart';
import 'overlay_event.dart';
import 'overlay_request.dart';

/// Reports facts about the phone and shows/hides the overlay. Pure Dart
/// interface (constitution II, III): the Kotlin side reports facts only and the
/// app decides what to do with them. Tests use `FakeContextGate`.
abstract class ContextGate {
  /// Reads the phone's state once, on demand (no background polling).
  Future<ContextSnapshot> snapshot();

  Future<bool> hasOverlayPermission();
  Future<bool> hasUsageAccess();

  /// Notifications for this app are allowed (Android 13+ needs the user's OK;
  /// background mode's keep-watch notice is hidden without it).
  Future<bool> hasNotificationPermission();

  /// Opens the matching system settings screen. Call only after the app has
  /// shown its own explanation (constitution VI); the gate never asks by itself.
  Future<void> requestOverlayPermission();
  Future<void> requestUsageAccess();
  Future<void> requestNotificationPermission();

  /// Shows one bubble over other apps (spec 005). Refused with a
  /// `PlatformException(code: 'no_overlay_permission')` when the permission is off.
  Future<void> showOverlay(OverlayRequest request);
  Future<void> hideOverlay();

  /// What happened to bubbles: tapped, or left on its own. Hiding on request
  /// sends no event.
  Stream<OverlayEvent> get overlayEvents;

  /// Background mode (spec 011): a foreground service keeps OJO's Dart code
  /// alive after the app is closed so the bubble can still appear. Opt-in:
  /// only the user's switch calls [startBackground]. Starting twice is safe.
  Future<void> startBackground();
  Future<void> stopBackground();
  Future<bool> isBackgroundRunning();
}
