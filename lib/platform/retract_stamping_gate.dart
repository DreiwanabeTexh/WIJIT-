import 'context_gate.dart';
import 'context_snapshot.dart';
import 'overlay_event.dart';
import 'overlay_request.dart';

/// A [ContextGate] that adds the user's auto-retract time to every bubble it
/// shows and passes everything else straight through. The brain (lib/domain/)
/// builds its bubbles without it, so the background service wraps its gate here
/// and the Settings slider reaches the overlay window. Pure Dart.
class RetractStampingGate implements ContextGate {
  RetractStampingGate(this._inner, this._retractSeconds);

  final ContextGate _inner;

  /// Read for every bubble, so a slider change applies to the next one.
  final Future<int> Function() _retractSeconds;

  @override
  Future<void> showOverlay(OverlayRequest request) async {
    var stamped = request;
    if (request.retractSeconds == null) {
      try {
        stamped = request.copyWith(retractSeconds: await _retractSeconds());
      } catch (_) {
        // Unreadable settings: show it anyway with native's default time.
      }
    }
    return _inner.showOverlay(stamped);
  }

  @override
  Future<ContextSnapshot> snapshot() => _inner.snapshot();
  @override
  Future<bool> hasOverlayPermission() => _inner.hasOverlayPermission();
  @override
  Future<bool> hasUsageAccess() => _inner.hasUsageAccess();
  @override
  Future<bool> hasNotificationPermission() =>
      _inner.hasNotificationPermission();
  @override
  Future<void> requestOverlayPermission() => _inner.requestOverlayPermission();
  @override
  Future<void> requestUsageAccess() => _inner.requestUsageAccess();
  @override
  Future<void> requestNotificationPermission() =>
      _inner.requestNotificationPermission();
  @override
  Future<void> hideOverlay() => _inner.hideOverlay();
  @override
  Stream<OverlayEvent> get overlayEvents => _inner.overlayEvents;
  @override
  Future<void> startBackground() => _inner.startBackground();
  @override
  Future<void> stopBackground() => _inner.stopBackground();
  @override
  Future<bool> isBackgroundRunning() => _inner.isBackgroundRunning();
}
