import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/app_data.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/features/alarm_feature.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';

void main() {
  final now = DateTime(2026, 11, 23, 9);

  test('seeds the default reminders on the first run only', () async {
    final db = WijitDatabase.inMemory();
    final first = await openAppData(
      open: () async => db,
      scheduler: FakeAlarmScheduler(FakeClock(now)),
      clock: FakeClock(now),
    );
    expect(first, isNotNull);
    final seeded = (await first!.data.reminders.getAll()).length;
    expect(seeded, greaterThan(0));

    // A second start (for example the background engine) must not duplicate them.
    final second = await openAppData(
      open: () async => db,
      scheduler: FakeAlarmScheduler(FakeClock(now)),
      clock: FakeClock(now),
    );
    expect((await second!.data.reminders.getAll()).length, seeded);
  });

  test('returns null instead of throwing when the database cannot open', () async {
    final result = await openAppData(
      open: () async => throw StateError('disk full'),
      scheduler: FakeAlarmScheduler(FakeClock(now)),
      clock: FakeClock(now),
    );
    expect(result, isNull);
  });

  test('re-arms a stored future hard alarm on startup', () async {
    final db = WijitDatabase.inMemory();
    final clock = FakeClock(now);
    final scheduler = FakeAlarmScheduler(clock);
    final boot = await openAppData(open: () async => db, scheduler: scheduler, clock: clock);

    // An alarm for 10:00 today, then simulate losing it (the process was killed and the OS dropped it).
    final alarms = AlarmFeature(boot!.data.reminders, clock, alarmScheduler: scheduler);
    final alarm = await alarms.create(title: 'Take a break', timeOfDayMinutes: 10 * 60);
    expect(await scheduler.pending(), isNotEmpty);
    for (final r in await scheduler.pending()) {
      await scheduler.cancel(r.id);
    }
    expect(await scheduler.pending(), isEmpty);

    await openAppData(open: () async => db, scheduler: scheduler, clock: clock);
    final pending = await scheduler.pending();
    expect(pending.map((r) => r.title), contains(alarm.title));
  });
}
