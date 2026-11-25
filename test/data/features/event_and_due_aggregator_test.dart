import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/features/alarm_feature.dart';
import 'package:wijit/data/features/due_items_aggregator.dart';
import 'package:wijit/data/features/event_feature.dart';
import 'package:wijit/data/features/med_feature.dart';
import 'package:wijit/data/features/timer_feature.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';

void main() {
  group('EventFeature, FeatureDueChecker & HardAlarmCoordinator', () {
    test(
      'supports event & leap-day birthday CRUD, upcoming, and unified DueItemsSnapshot',
      () async {
        // Non-leap year Feb 28, 2027 08:30 (Sunday)
        final now = DateTime(2027, 2, 28, 8, 30);
        final clock = FakeClock(now);
        final data = WijitData.fromDatabase(WijitDatabase.inMemory());
        addTearDown(data.close);
        final scheduler = FakeAlarmScheduler(clock);

        final alarms = AlarmFeature(
          data.reminders,
          clock,
          alarmScheduler: scheduler,
        );
        final timers = TimerFeature(data.timers, clock);
        final meds = MedFeature(data.meds, clock, alarmScheduler: scheduler);
        final events = EventFeature(data.events, clock);
        final checker = FeatureDueChecker(
          alarms: alarms,
          timers: timers,
          meds: meds,
          events: events,
          clock: clock,
        );

        // 1. Alarm due at 08:30 today
        final alarm = await alarms.create(
          title: 'Sunday alarm',
          timeOfDayMinutes: 8 * 60 + 30,
        );

        // 2. Timer started 5 min ago for 5 min -> due now
        final timerClock = FakeClock(now.subtract(const Duration(minutes: 5)));
        final setupTimers = TimerFeature(data.timers, timerClock);
        final timer = await setupTimers.create(
          label: 'Tea timer',
          durationSeconds: 300,
        );
        await setupTimers.start(timer.id);

        // 3. Medication due at 08:00 today (untaken)
        final med = await meds.create(
          name: 'Zinc',
          dosage: '1 tablet',
          scheduleMinutesOfDay: const [8 * 60],
        );

        // 4. Leap-day birthday (Feb 29, 09:00, remind 60 min before -> due at 08:30 on Feb 28!)
        final bday = await events.create(
          title: 'Leap Friend Birthday',
          eventDate: DateTime(2000, 2, 29, 9, 0),
          isBirthday: true,
          remindBeforeMinutes: 60,
        );
        expect(await events.listBirthdays(), [bday]);
        expect(await events.getUpcoming(horizon: const Duration(days: 7)), [
          bday,
        ]);

        // Edit and delete smoke test on a secondary event
        final extra = await events.create(
          title: 'Draft meeting',
          eventDate: now.add(const Duration(days: 3)),
        );
        await events.edit(extra.copyWith(title: 'Final meeting'));
        expect(
          (await events.listAll()).any((e) => e.title == 'Final meeting'),
          isTrue,
        );
        await events.delete(extra.id);

        // Unified due snapshot aggregates all 4 due feature items!
        final snapshot = await checker.checkDue();
        expect(snapshot.checkedAt, now);
        expect(snapshot.isEmpty, isFalse);
        expect(snapshot.totalCount, 4);
        expect(snapshot.dueAlarms.map((a) => a.id), [alarm.id]);
        expect(snapshot.dueTimers.map((t) => t.id), [timer.id]);
        expect(snapshot.dueMedDoses.map((d) => d.medication.id), [med.id]);
        expect(snapshot.dueEvents.map((e) => e.id), [bday.id]);

        // HardAlarmCoordinator keeps both alarm and med IDs non-colliding and listens to rang
        final coordinator = HardAlarmCoordinator(
          alarms: alarms,
          meds: meds,
          scheduler: scheduler,
        );
        coordinator.startListening();
        addTearDown(coordinator.dispose);

        await coordinator.reconcileAll();
        final pending = await scheduler.pending();
        expect(pending, hasLength(2));
        expect(pending.map((p) => p.id).toSet(), hasLength(2));
      },
    );

    test(
      'acknowledgeDueOccurrence suppresses this occurrence while yearly birthdays still fire next year',
      () async {
        final now2027 = DateTime(2027, 2, 28, 8, 30);
        final clock = FakeClock(now2027);
        final data = WijitData.fromDatabase(WijitDatabase.inMemory());
        addTearDown(data.close);
        final events = EventFeature(data.events, clock);

        final bday = await events.create(
          title: 'Leap Friend Birthday',
          eventDate: DateTime(2000, 2, 29, 9, 0),
          isBirthday: true,
          remindBeforeMinutes: 60,
        );

        // Due at 2027-02-28 08:30 before acknowledgement.
        expect((await events.getDue()).map((e) => e.id), [bday.id]);

        // Acknowledge this year's occurrence -> no longer due at 08:30 or 08:45.
        await events.acknowledgeDueOccurrence(bday.id);
        expect(await events.getDue(), isEmpty);
        clock.advance(const Duration(minutes: 15));
        expect(await events.getDue(), isEmpty);

        // Next year (leap year 2028-02-29 08:30) -> automatically due again!
        final clock2028 = FakeClock(DateTime(2028, 2, 29, 8, 30));
        final events2028 = EventFeature(data.events, clock2028);
        expect((await events2028.getDue()).map((e) => e.id), [bday.id]);
      },
    );
  });
}
