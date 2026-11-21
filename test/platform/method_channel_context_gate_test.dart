import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/context_gate.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/method_channel_context_gate.dart';
import 'package:wijit/platform/overlay_event.dart';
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

  group('notification permission', () {
    test('maps the native bool and defaults to false on failure', () async {
      stub((call) async => call.method == 'hasNotificationPermission');
      expect(await gate.hasNotificationPermission(), isTrue);
      stub((call) async => throw PlatformException(code: 'boom'));
      expect(await gate.hasNotificationPermission(), isFalse);
    });

    test('request invokes the matching native method', () async {
      stub((call) async => null);
      await gate.requestNotificationPermission();
      expect(calls.single.method, 'requestNotificationPermission');
    });
  });

  group('background mode', () {
    test('start and stop invoke the matching native methods', () async {
      stub((call) async => null);
      await gate.startBackground();
      await gate.stopBackground();
      expect(calls.map((c) => c.method), ['startBackground', 'stopBackground']);
      expect(calls.first.arguments, isNull,
          reason: 'the app never sends the debug-only nudge argument');
    });

    test('isBackgroundRunning maps the native bool', () async {
      stub((call) async => true);
      expect(await gate.isBackgroundRunning(), isTrue);
    });

    test('isBackgroundRunning is false when native fails or is missing',
        () async {
      stub((call) async => throw PlatformException(code: 'boom'));
      expect(await gate.isBackgroundRunning(), isFalse);
      stub(null);
      expect(await gate.isBackgroundRunning(), isFalse);
    });
  });

  group('overlay events from native', () {
    Future<void> fromNative(String method, Object? args) async {
      final data =
          const StandardMethodCodec().encodeMethodCall(MethodCall(method, args));
      await messenger.handlePlatformMessage(
          MethodChannelContextGate.channelName, data, (_) {});
    }

    test('actionTapped and retracted arrive on overlayEvents, in order',
        () async {
      final received = <OverlayEvent>[];
      final sub = gate.overlayEvents.listen(received.add);
      await fromNative('overlayEvent', 'actionTapped');
      await fromNative('overlayEvent', 'retracted');
      await Future<void>.delayed(Duration.zero);
      expect(received, [OverlayEvent.actionTapped, OverlayEvent.retracted]);
      await sub.cancel();
    });

    test('an unknown event or method is ignored', () async {
      final received = <OverlayEvent>[];
      final sub = gate.overlayEvents.listen(received.add);
      await fromNative('overlayEvent', 'somethingNew');
      await fromNative('otherMethod', 'actionTapped');
      await Future<void>.delayed(Duration.zero);
      expect(received, isEmpty);
      await sub.cancel();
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
