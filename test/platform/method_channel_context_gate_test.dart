import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/context_gate.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/method_channel_context_gate.dart';
import 'package:wijit/platform/overlay_request.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.wijit/context_gate');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void stub(Future<Object?> Function(MethodCall call)? handler) {
    messenger.setMockMethodCallHandler(channel, handler == null
        ? null
        : (call) {
            calls.add(call);
            return handler(call);
          });
  }

  setUp(calls.clear);
  tearDown(() => stub(null));

  final gate = MethodChannelContextGate();

  test('uses the agreed channel name and is a ContextGate', () {
    expect(gate, isA<ContextGate>());
    expect(MethodChannelContextGate.channelName, 'com.wijit/context_gate');
  });

  group('snapshot', () {
    test('parses the native map, keeping nulls as unavailable', () async {
      stub((call) async => {
            'foregroundPackage': 'com.game',
            'isGameLikely': true,
            'isFullscreenLandscapeVideo': false,
            'isInCall': null,
            'isDnd': false,
          });
      expect(
        await gate.snapshot(),
        const ContextSnapshot(
          foregroundPackage: 'com.game',
          isGameLikely: true,
          isFullscreenLandscapeVideo: false,
          isInCall: null,
          isDnd: false,
        ),
      );
      expect(calls.single.method, 'snapshot');
    });

    test('a native failure gives an all-unavailable snapshot, not a crash',
        () async {
      stub((call) async => throw PlatformException(code: 'boom'));
      expect(await gate.snapshot(), const ContextSnapshot.unavailable());
    });

    test('a missing native side gives an all-unavailable snapshot', () async {
      stub(null); // no handler registered -> MissingPluginException
      expect(await gate.snapshot(), const ContextSnapshot.unavailable());
    });

    test('a null reply gives an all-unavailable snapshot', () async {
      stub((call) async => null);
      expect(await gate.snapshot(), const ContextSnapshot.unavailable());
    });
  });

  group('permissions', () {
    test('map the native bool', () async {
      stub((call) async => call.method == 'hasOverlayPermission');
      expect(await gate.hasOverlayPermission(), isTrue);
      expect(await gate.hasUsageAccess(), isFalse);
    });

    test('default to not granted on failure', () async {
      stub((call) async => throw PlatformException(code: 'boom'));
      expect(await gate.hasOverlayPermission(), isFalse);
      expect(await gate.hasUsageAccess(), isFalse);
    });

    test('request methods invoke the matching native method', () async {
      stub((call) async => null);
      await gate.requestOverlayPermission();
      await gate.requestUsageAccess();
      expect(calls.map((c) => c.method),
          ['requestOverlayPermission', 'requestUsageAccess']);
    });
  });

  group('overlay', () {
    test('showOverlay sends the request map, hideOverlay sends no arguments',
        () async {
      stub((call) async => null);
      const req = OverlayRequest(
        pose: 'peek',
        text: 'Stretch?',
        actionLabel: 'Later',
        corner: OverlayCorner.bottomRight,
      );
      await gate.showOverlay(req);
      await gate.hideOverlay();
      expect(calls[0].method, 'showOverlay');
      expect(calls[0].arguments, req.toMap());
      expect(calls[1].method, 'hideOverlay');
      expect(calls[1].arguments, isNull);
    });
  });
}
