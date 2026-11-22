import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/alarm_event.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/alarm_scheduler.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';

void main() {
  late FakeClock clock;
  late FakeAlarmScheduler scheduler;

  AlarmRequest alarm(int id, Duration fromNow, {String title = 'Wake up'}) =>
      AlarmRequest(
        id: id,
        at: clock.now().add(fromNow),
        title: title,
        message: '',
        kind: AlarmKind.alarm,
      );

  setUp(() {
    clock = FakeClock(DateTime.utc(2026, 11, 23, 6, 0));
    scheduler = FakeAlarmScheduler(clock);
  });

  test('is an AlarmScheduler', () {
    expect(scheduler, isA<AlarmScheduler>());
  });

  test('pending lists scheduled alarms sorted by time', () async {
    await scheduler.schedule(alarm(2, const Duration(hours: 2)));
    await scheduler.schedule(alarm(1, const Duration(hours: 1)));
    expect((await scheduler.pending()).map((a) => a.id), [1, 2]);
  });

  test('scheduling the same id replaces the earlier alarm', () async {
    await scheduler.schedule(alarm(1, const Duration(hours: 1), title: 'old'));
    await scheduler.schedule(alarm(1, const Duration(hours: 3), title: 'new'));
    final pending = await scheduler.pending();
    expect(pending, hasLength(1));
    expect(pending.single.title, 'new');
  });

  test('cancel removes it; cancelling an unknown id is harmless', () async {
    await scheduler.schedule(alarm(1, const Duration(hours: 1)));
    await scheduler.cancel(1);
    await scheduler.cancel(99);
    expect(await scheduler.pending(), isEmpty);
  });

  test('a time in the past (or right now) is refused with a reason', () async {
    expect(
      () => scheduler.schedule(alarm(1, const Duration(seconds: -1))),
      throwsA(isA<AlarmRefused>().having((e) => e.reason, 'reason', 'time_in_past')),
    );
    expect(
      () => scheduler.schedule(alarm(1, Duration.zero)),
      throwsA(isA<AlarmRefused>()),
    );
    expect(await scheduler.pending(), isEmpty);
  });

  test('fire removes the alarm and emits rang', () async {
    await scheduler.schedule(alarm(1, const Duration(hours: 1)));
    final events = <AlarmEvent>[];
    final sub = scheduler.events.listen(events.add);
    scheduler.fire(1);
    await Future<void>.delayed(Duration.zero);
    expect(events, [const AlarmEvent(1, AlarmEventType.rang)]);
    expect(await scheduler.pending(), isEmpty);
    await sub.cancel();
  });

  test('snooze puts it back five minutes later and emits snoozed', () async {
    await scheduler.schedule(alarm(1, const Duration(hours: 1), title: 'Vitamin C'));
    scheduler.fire(1);
    final events = <AlarmEvent>[];
    final sub = scheduler.events.listen(events.add);
    scheduler.snooze(1);
    await Future<void>.delayed(Duration.zero);
    final pending = await scheduler.pending();
    expect(pending.single.at, clock.now().add(const Duration(minutes: 5)));
    expect(pending.single.title, 'Vitamin C');
    expect(events.single, const AlarmEvent(1, AlarmEventType.snoozed));
    await sub.cancel();
  });

  test('stop emits stopped', () async {
    final events = <AlarmEvent>[];
    final sub = scheduler.events.listen(events.add);
    scheduler.stop(1);
    await Future<void>.delayed(Duration.zero);
    expect(events.single, const AlarmEvent(1, AlarmEventType.stopped));
    await sub.cancel();
  });
}
