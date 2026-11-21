import 'dart:async';

import 'context_gate.dart';
import 'context_snapshot.dart';
import 'overlay_event.dart';
import 'overlay_request.dart';

/// Test double: returns scripted snapshots and records what the app asked for.
/// Pure Dart, no device needed.
class FakeContextGate implements ContextGate {
  FakeContextGate(
    List<ContextSnapshot> script, {
    this.hasOverlay = false,
    this.hasUsage = false,
    this.hasNotifications = false,
  }) : _script = List.unmodifiable(script);

  final List<ContextSnapshot> _script;

  /// Flip these in a test to act like the user granted a permission.
  bool hasOverlay;
  bool hasUsage;
  bool hasNotifications;

  int snapshotCount = 0;
  final List<OverlayRequest> shownRequests = [];
  int hideCount = 0;
  int overlayPermissionRequests = 0;
  int usageAccessRequests = 0;
  int notificationPermissionRequests = 0;

  @override
  Future<ContextSnapshot> snapshot() async {
    final i = snapshotCount++;
    if (_script.isEmpty) return const ContextSnapshot.unavailable();
    return _script[i < _script.length ? i : _script.length - 1];
  }

  @override
  Future<bool> hasOverlayPermission() async => hasOverlay;

  @override
  Future<bool> hasUsageAccess() async => hasUsage;

  @override
  Future<bool> hasNotificationPermission() async => hasNotifications;

  @override
  Future<void> requestOverlayPermission() async => overlayPermissionRequests++;

  @override
  Future<void> requestNotificationPermission() async =>
      notificationPermissionRequests++;

  @override
  Future<void> requestUsageAccess() async => usageAccessRequests++;

  @override
  Future<void> showOverlay(OverlayRequest request) async =>
      shownRequests.add(request);

  @override
  Future<void> hideOverlay() async => hideCount++;

  bool backgroundRunning = false;
  int backgroundStarts = 0;
  int backgroundStops = 0;

  @override
  Future<void> startBackground() async {
    backgroundStarts++;
    backgroundRunning = true;
  }

  @override
  Future<void> stopBackground() async {
    backgroundStops++;
    backgroundRunning = false;
  }

  @override
  Future<bool> isBackgroundRunning() async => backgroundRunning;

  final _events = StreamController<OverlayEvent>.broadcast();

  @override
  Stream<OverlayEvent> get overlayEvents => _events.stream;

  /// Simulate the user tapping, or the bubble leaving on its own.
  void emitOverlayEvent(OverlayEvent event) => _events.add(event);
}
