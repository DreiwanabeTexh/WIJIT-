import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/fakes/in_memory_med_repository.dart';
import 'package:wijit/data/fakes/in_memory_reminder_repository.dart';
import 'package:wijit/data/features/alarm_feature.dart';
import 'package:wijit/data/features/med_feature.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/alarm_event.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';

void main() {
  // Monday 2026-11-23 06:00
  final mon0600 = DateTime(2026, 11, 23, 6, 0);

  group('AlarmFeature', () {
    test(
      'CRUD, due check within grace window, and AlarmScheduler sync + rang re-arm',
      () async {
        final clock = FakeClock(mon0600);
        final scheduler = FakeAlarmScheduler(clock);
        final feature = AlarmFeature(
          InMemoryReminderRepository(),
          clock,
          alarmScheduler: scheduler,
        );

        // Create weekday alarm at 06:30 -> auto-scheduled for today 06:30
        final alarm = await feature.create(
          title: 'Morning classes',
          timeOfDayMinutes: 6 * 60 + 30,
          repeatDays: const {1, 2, 3, 4, 5},
          message: 'Time to get up',
        );
        final nativeId = AlarmFeature.nativeAlarmIdFor(alarm.id);
        expect(await scheduler.pending(), [
          AlarmRequest(
            id: nativeId,
            at: DateTime(2026, 11, 23, 6, 30),
            title: 'Morning classes',
            message: 'Time to get up',
            kind: AlarmKind.alarm,
          ),
        ]);

        // Not due at 06:29; due at 06:30 and 06:40; past 15-min grace at 06:46
        clock.advance(const Duration(minutes: 29));
        expect(await feature.getDue(), isEmpty);

        clock.advance(const Duration(minutes: 1)); // 06:30
        expect((await feature.getDue()).map((a) => a.id), [alarm.id]);

        // Simulate rang at 06:30 -> re-arms for Tuesday 06:30
        scheduler.fire(nativeId);
        await feature.handleAlarmEvent(
          AlarmEvent(nativeId, AlarmEventType.rang),
        );
        final pendingAfterRang = await scheduler.pending();
        expect(pendingAfterRang, hasLength(1));
        expect(pendingAfterRang.first.at, DateTime(2026, 11, 24, 6, 30));

        // Edit alarm to 07:00 -> replaces pending native alarm
        await feature.edit(
          alarm.copyWith(timeOfDayMinutes: 7 * 60, updatedAt: clock.now()),
        );
        expect(
          (await scheduler.pending()).first.at,
          DateTime(2026, 11, 23, 7, 0),
        );

        // Disable cancels native alarm and removes from due checks
        await feature.setEnabled(alarm.id, false);
        expect(await scheduler.pending(), isEmpty);
        expect(await feature.getDue(), isEmpty);

        // Re-enable and reconcile restores alarm cleanly even after external clear
        await feature.setEnabled(alarm.id, true);
        await scheduler.cancel(nativeId); // simulates OS force-stop wipe
        expect(await scheduler.pending(), isEmpty);
        await feature.reconcileAll();
        expect(await scheduler.pending(), hasLength(1));

        // Delete cancels native alarm and removes from repo
        await feature.delete(alarm.id);
        expect(await scheduler.pending(), isEmpty);
        expect(await feature.listAll(), isEmpty);
      },
    );
  });

  group('MedFeature', () {
    test(
      'multi-dose due windows, markTaken suppression, and non-colliding AlarmScheduler sync',
      () async {
        final clock = FakeClock(DateTime(2026, 11, 23, 7, 30));
        final scheduler = FakeAlarmScheduler(clock);
        final feature = MedFeature(
          InMemoryMedRepository(),
          clock,
          alarmScheduler: scheduler,
        );

        final med = await feature.create(
          name: 'Vitamin C',
          dosage: '500 mg',
          scheduleMinutesOfDay: const [8 * 60, 20 * 60],
          notes: 'With meals',
        );

        // Two distinct medication alarms scheduled (08:00 and 20:00)
        final pending = await scheduler.pending();
        expect(pending, hasLength(2));
        expect(pending.every((r) => r.kind == AlarmKind.medication), isTrue);
        expect(pending[0].id, MedFeature.nativeAlarmIdForDose(med.id, 0));
        expect(pending[1].id, MedFeature.nativeAlarmIdForDose(med.id, 1));
        expect(pending[0].at, DateTime(2026, 11, 23, 8, 0));
        expect(pending[1].at, DateTime(2026, 11, 23, 20, 0));

        // At 07:30 -> not due yet
        expect(await feature.getDue(), isEmpty);

        // At 08:10 -> dose 0 (08:00) is due
        clock.advance(const Duration(minutes: 40));
        final dueMorning = await feature.getDue();
        expect(dueMorning, hasLength(1));
        expect(dueMorning.first.doseIndex, 0);
        expect(dueMorning.first.scheduledFor, DateTime(2026, 11, 23, 8, 0));

        // Mark taken at 08:12 -> checking at 08:15 reports nothing due
        clock.advance(const Duration(minutes: 2));
        await feature.markTaken(med.id);
        clock.advance(const Duration(minutes: 3));
        expect(await feature.getDue(), isEmpty);

        // Advance to 20:05 -> evening dose (dose 1) IS due!
        clock.advance(const Duration(hours: 11, minutes: 50));
        final dueEvening = await feature.getDue();
        expect(dueEvening, hasLength(1));
        expect(dueEvening.first.doseIndex, 1);
        expect(dueEvening.first.scheduledFor, DateTime(2026, 11, 23, 20, 0));

        // Shrinking doses on edit from 2 doses down to 1 cancels old dose slot 1
        await feature.edit(
          (await feature.listAll()).first.copyWith(
            scheduleMinutesOfDay: const [9 * 60],
            updatedAt: clock.now(),
          ),
        );
        final afterShrink = await scheduler.pending();
        expect(afterShrink, hasLength(1));
        expect(
          afterShrink.first.id,
          MedFeature.nativeAlarmIdForDose(med.id, 0),
        );
        expect(afterShrink.first.at, DateTime(2026, 11, 24, 9, 0));

        // rang event on dose 0 re-arms next day
        final dose0Id = MedFeature.nativeAlarmIdForDose(med.id, 0);
        clock.advance(
          const Duration(hours: 12, minutes: 55),
        ); // 2026-11-24 09:00
        scheduler.fire(dose0Id);
        await feature.handleAlarmEvent(
          AlarmEvent(dose0Id, AlarmEventType.rang),
        );
        expect(
          (await scheduler.pending()).first.at,
          DateTime(2026, 11, 25, 9, 0),
        );

        // Delete cancels all native alarms for this med
        await feature.delete(med.id);
        expect(await scheduler.pending(), isEmpty);
        expect(await feature.listAll(), isEmpty);
      },
    );
  });
}
