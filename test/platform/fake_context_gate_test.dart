import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/context_gate.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/overlay_event.dart';
import 'package:wijit/platform/overlay_request.dart';

void main() {
  const idle = ContextSnapshot(
    foregroundPackage: 'com.chat',
    isGameLikely: false,
    isFullscreenLandscapeVideo: false,
    isInCall: false,
    isDnd: false,
  );
  const game = ContextSnapshot(
    foregroundPackage: 'com.game',
    isGameLikely: true,
    isFullscreenLandscapeVideo: false,
    isInCall: false,
    isDnd: false,
  );

  group('FakeContextGate', () {
    test('is a ContextGate', () {
      expect(FakeContextGate(const []), isA<ContextGate>());
    });

    test('returns scripted snapshots in order, then repeats the last', () async {
      final gate = FakeContextGate(const [game, idle]);
      expect(await gate.snapshot(), game);
      expect(await gate.snapshot(), idle);
      expect(await gate.snapshot(), idle);
      expect(gate.snapshotCount, 3);
    });

    test('an empty script reports everything as unavailable', () async {
      expect(
        await FakeContextGate(const []).snapshot(),
        const ContextSnapshot.unavailable(),
      );
    });

    test('records show and hide overlay calls', () async {
      final gate = FakeContextGate(const [idle]);
      const req = OverlayRequest(
        pose: 'peek',
        text: 'Stretch?',
        actionLabel: 'Later',
        corner: OverlayCorner.bottomRight,
      );
      await gate.showOverlay(req);
      await gate.hideOverlay();
      expect(gate.shownRequests, [req]);
      expect(gate.hideCount, 1);
    });

    test('permission flags start as given and requests are counted', () async {
      final gate = FakeContextGate(const [idle], hasOverlay: true);
      expect(await gate.hasOverlayPermission(), isTrue);
      expect(await gate.hasUsageAccess(), isFalse);
      await gate.requestUsageAccess();
      await gate.requestOverlayPermission();
      await gate.requestOverlayPermission();
      expect(gate.usageAccessRequests, 1);
      expect(gate.overlayPermissionRequests, 2);
    });

    test('a test can emit overlay events and listeners get them in order',
        () async {
      final gate = FakeContextGate(const []);
      final received = <OverlayEvent>[];
      final sub = gate.overlayEvents.listen(received.add);
      gate.emitOverlayEvent(OverlayEvent.actionTapped);
      gate.emitOverlayEvent(OverlayEvent.retracted);
      await Future<void>.delayed(Duration.zero);
      expect(received, [OverlayEvent.actionTapped, OverlayEvent.retracted]);
      await sub.cancel();
    });

    test('notification permission: flag and request count', () async {
      final gate = FakeContextGate(const []);
      expect(await gate.hasNotificationPermission(), isFalse);
      await gate.requestNotificationPermission();
      expect(gate.notificationPermissionRequests, 1);
      gate.hasNotifications = true;
      expect(await gate.hasNotificationPermission(), isTrue);
    });

    test('background mode: state and calls are tracked, start is idempotent',
        () async {
      final gate = FakeContextGate(const []);
      expect(await gate.isBackgroundRunning(), isFalse);
      await gate.startBackground();
      await gate.startBackground();
      expect(await gate.isBackgroundRunning(), isTrue);
      expect(gate.backgroundStarts, 2);
      await gate.stopBackground();
      expect(await gate.isBackgroundRunning(), isFalse);
      expect(gate.backgroundStops, 1);
    });

    test('a test can flip a permission as if the user granted it', () async {
      final gate = FakeContextGate(const [idle]);
      expect(await gate.hasUsageAccess(), isFalse);
      gate.hasUsage = true;
      expect(await gate.hasUsageAccess(), isTrue);
    });
  });
}
