import 'package:wijit/platform/context_gate.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/overlay_event.dart';
import 'package:wijit/platform/overlay_request.dart';

/// For Patrol tests (checkpoint 7): the real phone bridge, so the real overlay
/// shows over the emulator, except that the test decides whether a game is in
/// front. The emulator has no games installed, and the call and DND facts are
/// often unknown there (which D3 treats as "stay quiet"), so the snapshot is
/// pinned to a known state: a game while [gaming] is true, otherwise free.
///
/// ```dart
/// final gate = PretendGameGate(MethodChannelContextGate());
/// final brain = buildOjoBrain(data: WijitData.inMemory(), gate: gate, clock: clock);
/// gate.gaming = true;  // OJO must stay quiet
/// gate.gaming = false; // the held nudge may come back
/// ```
class PretendGameGate implements ContextGate {
  PretendGameGate(this._real);
  final ContextGate _real;

  /// A game is in front while this is true.
  bool gaming = false;

  /// Optional screen-on time, for screen-time tests (D6). Null = unknown.
  DateTime? screenOnSince;

  static const gamePackage = 'com.example.game';

  @override
  Future<ContextSnapshot> snapshot() async => ContextSnapshot(
    foregroundPackage: gaming ? gamePackage : 'com.example.notes',
    isGameLikely: gaming,
    isFullscreenLandscapeVideo: false,
    isInCall: false,
    isDnd: false,
    screenOnSince: screenOnSince,
  );

  // Everything else is the real bridge.
  @override
  Future<bool> hasOverlayPermission() => _real.hasOverlayPermission();
  @override
  Future<bool> hasUsageAccess() => _real.hasUsageAccess();
  @override
  Future<bool> hasNotificationPermission() => _real.hasNotificationPermission();
  @override
  Future<void> requestOverlayPermission() => _real.requestOverlayPermission();
  @override
  Future<void> requestUsageAccess() => _real.requestUsageAccess();
  @override
  Future<void> requestNotificationPermission() =>
      _real.requestNotificationPermission();
  @override
  Future<void> showOverlay(OverlayRequest request) =>
      _real.showOverlay(request);
  @override
  Future<void> hideOverlay() => _real.hideOverlay();
  @override
  Stream<OverlayEvent> get overlayEvents => _real.overlayEvents;
  @override
  Future<void> startBackground() => _real.startBackground();
  @override
  Future<void> stopBackground() => _real.stopBackground();
  @override
  Future<bool> isBackgroundRunning() => _real.isBackgroundRunning();
}
