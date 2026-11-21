import 'context_snapshot.dart';
import 'overlay_request.dart';

/// Reports facts about the phone and shows/hides the overlay. Pure Dart
/// interface (constitution II, III): the Kotlin side reports facts only and the
/// app decides what to do with them. Tests use `FakeContextGate`.
abstract class ContextGate {
  /// Reads the phone's state once, on demand (no background polling).
  Future<ContextSnapshot> snapshot();

  Future<bool> hasOverlayPermission();
  Future<bool> hasUsageAccess();

  /// Opens the matching system settings screen. Call only after the app has
  /// shown its own explanation (constitution VI); the gate never asks by itself.
  Future<void> requestOverlayPermission();
  Future<void> requestUsageAccess();

  /// Contract only here; the real overlay window is spec 005.
  Future<void> showOverlay(OverlayRequest request);
  Future<void> hideOverlay();
}
