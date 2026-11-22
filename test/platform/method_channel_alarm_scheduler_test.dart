import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/alarm_event.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/alarm_scheduler.dart';
import 'package:wijit/platform/method_channel_alarm_scheduler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.wijit/alarms');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void stub(Future<Object?> Function(MethodCall call)? handler) {
    messenger.setMockMethodCallHandler(
      channel,
      handler == null
          ? null
          : (call) {
              calls.add(call);
              return handler(call);
            },
    );
  }

  setUp(calls.clear);
  tearDown(() => stub(null));

  final scheduler = MethodChannelAlarmScheduler();
  final request = AlarmRequest(
    id: 3,
    at: DateTime.utc(2026, 11, 23, 8),
    title: 'Vitamin C',
    message: 'After breakfast',
    kind: AlarmKind.medication,
  );

  test('uses the agreed channel name and is an AlarmScheduler', () {
    expect(scheduler, isA<AlarmScheduler>());
    expect(MethodChannelAlarmScheduler.channelName, 'com.wijit/alarms');
  });

  test('schedule sends the request map; cancel sends the id', () async {
    stub((call) async => null);
    await scheduler.schedule(request);
    await scheduler.cancel(3);
    expect(calls[0].method, 'schedule');
    expect(calls[0].arguments, request.toMap());
    expect(calls[1].method, 'cancel');
    expect(calls[1].arguments, {'id': 3});
  });

  test('a time_in_past refusal becomes AlarmRefused', () async {
    stub((call) async => throw PlatformException(code: 'time_in_past'));
    expect(
      () => scheduler.schedule(request),
      throwsA(isA<AlarmRefused>().having((e) => e.reason, 'reason', 'time_in_past')),
    );
  });

  test('any other native failure also becomes AlarmRefused, not a crash', () async {
    stub((call) async => throw PlatformException(code: 'boom'));
    expect(() => scheduler.schedule(request), throwsA(isA<AlarmRefused>()));
  });

  test('pending parses the native list; failure or no native side gives empty', () async {
    stub((call) async => [request.toMap()]);
    expect(await scheduler.pending(), [request]);
    stub((call) async => throw PlatformException(code: 'boom'));
    expect(await scheduler.pending(), isEmpty);
    stub(null);
    expect(await scheduler.pending(), isEmpty);
  });

  group('events from native', () {
    Future<void> fromNative(String method, Object? args) async {
      final data = const StandardMethodCodec().encodeMethodCall(MethodCall(method, args));
      await messenger.handlePlatformMessage(
        MethodChannelAlarmScheduler.channelName,
        data,
        (_) {},
      );
    }

    test('rang, snoozed and stopped arrive in order; unknown things are ignored', () async {
      final received = <AlarmEvent>[];
      final sub = scheduler.events.listen(received.add);
      await fromNative('alarmEvent', {'id': 3, 'type': 'rang'});
      await fromNative('alarmEvent', {'id': 3, 'type': 'snoozed'});
      await fromNative('alarmEvent', {'id': 3, 'type': 'stopped'});
      await fromNative('alarmEvent', {'id': 3, 'type': 'mystery'});
      await fromNative('otherMethod', {'id': 3, 'type': 'rang'});
      await Future<void>.delayed(Duration.zero);
      expect(received.map((e) => e.type), [
        AlarmEventType.rang,
        AlarmEventType.snoozed,
        AlarmEventType.stopped,
      ]);
      await sub.cancel();
    });
  });
}
