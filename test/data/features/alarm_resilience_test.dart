import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/fakes/in_memory_med_repository.dart';
import 'package:wijit/data/fakes/in_memory_reminder_repository.dart';
import 'package:wijit/data/features/alarm_feature.dart';
import 'package:wijit/data/features/alarm_sync_issue.dart';
import 'package:wijit/data/features/due_items_aggregator.dart';
import 'package:wijit/data/features/med_feature.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/clock.dart';
import 'package:wijit/platform/alarm_event.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/alarm_scheduler.dart';
import 'package:wijit/platform/fake_alarm_scheduler.dart';

class _SelectiveRefusingAlarmScheduler implements AlarmScheduler {
  _SelectiveRefusingAlarmScheduler(this._delegate, {required this.refusalFor});

  final FakeAlarmScheduler _delegate;
  final String? Function(AlarmRequest request) refusalFor;

  @override
  Future<void> schedule(AlarmRequest request) async {
    final reason = refusalFor(request);
    if (reason != null) {
      throw AlarmRefused(reason);
    }
    await _delegate.schedule(request);
  }

  @override
  Future<void> cancel(int id) => _delegate.cancel(id);

  @override
  Future<List<AlarmRequest>> pending() => _delegate.pending();

  @override
  Stream<AlarmEvent> get events => _delegate.events;
}

class _ThrowingOnceReminderRepository extends InMemoryReminderRepository {
  bool shouldThrowOnGetById = false;
  Completer<void>? secondEventGate;

  @override
  Future<Reminder?> getById(int id) async {
    if (shouldThrowOnGetById) {
      shouldThrowOnGetById = false;
      throw StateError('transient storage failure');
    }
    if (secondEventGate != null) {
      await secondEventGate!.future;
    }
    return super.getById(id);
  }
}

void main() {
  final mon0600 = DateTime(2026, 11, 23, 6, 0);

  group('AlarmSyncIssue & refusal descriptions', () {
    test('describes known and unknown refusal codes clearly', () {
      expect(
        describeAlarmRefusal('exact_alarm_not_allowed').toLowerCase(),
        contains('exact alarm'),
      );
      expect(
        describeAlarmRefusal('time_in_past').toLowerCase(),
        contains('passed'),
      );
      expect(
        describeAlarmRefusal('not_available').toLowerCase(),
        contains('not available'),
      );
      expect(
        describeAlarmRefusal('schedule_failed').toLowerCase(),
        contains('schedule'),
      );
      expect(describeAlarmRefusal('custom_code'), isNotEmpty);
    });
  });

  group('AlarmFeature resilience', () {
    test(
      'create still saves to repository and records lastSyncIssue on AlarmRefused',
      () async {
        final clock = FakeClock(mon0600);
        final delegate = FakeAlarmScheduler(clock);
        final scheduler = _SelectiveRefusingAlarmScheduler(
          delegate,
          refusalFor: (_) => 'exact_alarm_not_allowed',
        );
        final issues = <AlarmSyncIssue>[];
        final repo = InMemoryReminderRepository();
        final feature = AlarmFeature(
          repo,
          clock,
          alarmScheduler: scheduler,
          onSyncIssue: issues.add,
        );

        final saved = await feature.create(
          title: 'Early quiz',
          timeOfDayMinutes: 7 * 60,
        );

        expect((await repo.getById(saved.id))?.title, 'Early quiz');
        expect(await scheduler.pending(), isEmpty);
        expect(feature.lastSyncIssue, isNotNull);
        expect(feature.lastSyncIssue!.reason, 'exact_alarm_not_allowed');
        expect(
          feature.lastSyncIssue!.nativeAlarmId,
          AlarmFeature.nativeAlarmIdFor(saved.id),
        );
        expect(issues, [feature.lastSyncIssue]);
      },
    );

    test(
      'reconcileAll continues arming remaining alarms when one is refused',
      () async {
        final clock = FakeClock(mon0600);
        final delegate = FakeAlarmScheduler(clock);
        final repo = InMemoryReminderRepository();

        // Create two alarms without scheduler first (simulates existing DB rows).
        final plainFeature = AlarmFeature(repo, clock);
        final refusedAlarm = await plainFeature.create(
          title: 'Refused alarm',
          timeOfDayMinutes: 7 * 60,
        );
        final okAlarm = await plainFeature.create(
          title: 'Healthy alarm',
          timeOfDayMinutes: 8 * 60,
        );

        final refusedNativeId = AlarmFeature.nativeAlarmIdFor(refusedAlarm.id);
        final scheduler = _SelectiveRefusingAlarmScheduler(
          delegate,
          refusalFor: (req) =>
              req.id == refusedNativeId ? 'schedule_failed' : null,
        );
        final feature = AlarmFeature(repo, clock, alarmScheduler: scheduler);

        final issues = await feature.reconcileAll();

        expect(issues, hasLength(1));
        expect(issues.first.nativeAlarmId, refusedNativeId);
        expect(issues.first.reason, 'schedule_failed');

        final pending = await scheduler.pending();
        expect(pending.map((p) => p.id), [
          AlarmFeature.nativeAlarmIdFor(okAlarm.id),
        ]);
      },
    );

    test('handleAlarmEvent(rang) auto-disables a one-off alarm', () async {
      final clock = FakeClock(mon0600);
      final scheduler = FakeAlarmScheduler(clock);
      final repo = InMemoryReminderRepository();
      final feature = AlarmFeature(repo, clock, alarmScheduler: scheduler);

      final oneOff = await repo.create(
        ReminderDraft(
          title: 'Dentist wake-up',
          kind: ReminderKind.alarm,
          priority: ReminderPriority.hard,
          scheduleType: ReminderScheduleType.oneOff,
          scheduledAt: DateTime(2026, 11, 23, 6, 30),
          createdAt: mon0600,
        ),
      );
      await feature.reconcileAll();
      final nativeId = AlarmFeature.nativeAlarmIdFor(oneOff.id);
      expect(await scheduler.pending(), hasLength(1));

      clock.advance(const Duration(minutes: 30)); // 06:30
      scheduler.fire(nativeId);
      await feature.handleAlarmEvent(AlarmEvent(nativeId, AlarmEventType.rang));

      final after = await repo.getById(oneOff.id);
      expect(after!.enabled, isFalse);
      expect(await scheduler.pending(), isEmpty);
    });

    test(
      'handleAlarmEvent(stopped) records an acted ReminderInstance and removes alarm from getDue()',
      () async {
        final clock = FakeClock(mon0600);
        final scheduler = FakeAlarmScheduler(clock);
        final repo = InMemoryReminderRepository();
        final feature = AlarmFeature(repo, clock, alarmScheduler: scheduler);

        final alarm = await feature.create(
          title: 'Daily standup',
          timeOfDayMinutes: 6 * 60 + 30,
        );
        final nativeId = AlarmFeature.nativeAlarmIdFor(alarm.id);

        clock.advance(const Duration(minutes: 30)); // 06:30
        expect((await feature.getDue()).map((a) => a.id), [alarm.id]);

        clock.advance(const Duration(minutes: 1)); // 06:31
        await feature.handleAlarmEvent(
          AlarmEvent(nativeId, AlarmEventType.stopped),
        );

        final latest = await repo.getLatestInstance(alarm.id);
        expect(latest, isNotNull);
        expect(latest!.status, ReminderInstanceStatus.acted);
        expect(latest.actedAt, clock.now());
        expect(await feature.getDue(), isEmpty);
      },
    );

    test(
      'handleAlarmEvent(snoozed) records a snoozed ReminderInstance 5 minutes ahead',
      () async {
        final clock = FakeClock(mon0600);
        final scheduler = FakeAlarmScheduler(clock);
        final repo = InMemoryReminderRepository();
        final feature = AlarmFeature(repo, clock, alarmScheduler: scheduler);

        final alarm = await feature.create(
          title: 'Morning classes',
          timeOfDayMinutes: 6 * 60 + 30,
        );
        final nativeId = AlarmFeature.nativeAlarmIdFor(alarm.id);

        clock.advance(const Duration(minutes: 30)); // 06:30
        await feature.handleAlarmEvent(
          AlarmEvent(nativeId, AlarmEventType.snoozed),
        );

        final latest = await repo.getLatestInstance(alarm.id);
        expect(latest, isNotNull);
        expect(latest!.status, ReminderInstanceStatus.snoozed);
        expect(
          latest.snoozedUntil,
          clock.now().add(const Duration(minutes: 5)),
        );
      },
    );
  });

  group('MedFeature resilience', () {
    test(
      'create still saves med and arms other doses when one dose throws AlarmRefused',
      () async {
        final clock = FakeClock(mon0600);
        final delegate = FakeAlarmScheduler(clock);
        final repo = InMemoryMedRepository();
        final issues = <AlarmSyncIssue>[];

        // First med gets id=1, so dose#0 is nativeAlarmIdForDose(1, 0).
        final refusedDose0 = MedFeature.nativeAlarmIdForDose(1, 0);
        final scheduler = _SelectiveRefusingAlarmScheduler(
          delegate,
          refusalFor: (req) =>
              req.id == refusedDose0 ? 'exact_alarm_not_allowed' : null,
        );
        final feature = MedFeature(
          repo,
          clock,
          alarmScheduler: scheduler,
          onSyncIssue: issues.add,
        );

        final saved = await feature.create(
          name: 'Vitamin C',
          dosage: '500 mg',
          scheduleMinutesOfDay: const [8 * 60, 20 * 60],
        );

        expect((await repo.getById(saved.id))?.name, 'Vitamin C');
        expect(feature.lastSyncIssue, isNotNull);
        expect(feature.lastSyncIssue!.nativeAlarmId, refusedDose0);
        expect(feature.lastSyncIssue!.reason, 'exact_alarm_not_allowed');
        expect(issues, [feature.lastSyncIssue]);

        // Dose #1 still got armed despite dose #0 failing.
        final pending = await scheduler.pending();
        expect(pending.map((p) => p.id), [
          MedFeature.nativeAlarmIdForDose(saved.id, 1),
        ]);
      },
    );

    test(
      'reconcileAll continues arming healthy meds when one fails and returns issues',
      () async {
        final clock = FakeClock(mon0600);
        final delegate = FakeAlarmScheduler(clock);
        final repo = InMemoryMedRepository();

        final plain = MedFeature(repo, clock);
        final refusedMed = await plain.create(
          name: 'Iron',
          dosage: '65 mg',
          scheduleMinutesOfDay: const [9 * 60],
        );
        final okMed = await plain.create(
          name: 'Zinc',
          dosage: '15 mg',
          scheduleMinutesOfDay: const [12 * 60],
        );

        final refusedId = MedFeature.nativeAlarmIdForDose(refusedMed.id, 0);
        final scheduler = _SelectiveRefusingAlarmScheduler(
          delegate,
          refusalFor: (req) => req.id == refusedId ? 'schedule_failed' : null,
        );
        final feature = MedFeature(repo, clock, alarmScheduler: scheduler);

        final issues = await feature.reconcileAll();

        expect(issues, hasLength(1));
        expect(issues.first.nativeAlarmId, refusedId);
        expect(issues.first.reason, 'schedule_failed');
        expect((await scheduler.pending()).map((p) => p.id), [
          MedFeature.nativeAlarmIdForDose(okMed.id, 0),
        ]);
      },
    );

    test(
      'handleAlarmEvent(rang) absorbs AlarmRefused and records lastSyncIssue',
      () async {
        final clock = FakeClock(mon0600);
        final delegate = FakeAlarmScheduler(clock);
        final repo = InMemoryMedRepository();
        final plain = MedFeature(repo, clock);
        final med = await plain.create(
          name: 'Vitamin D',
          dosage: '1000 IU',
          scheduleMinutesOfDay: const [8 * 60],
        );

        final scheduler = _SelectiveRefusingAlarmScheduler(
          delegate,
          refusalFor: (_) => 'exact_alarm_not_allowed',
        );
        final feature = MedFeature(repo, clock, alarmScheduler: scheduler);

        await feature.handleAlarmEvent(
          AlarmEvent(
            MedFeature.nativeAlarmIdForDose(med.id, 0),
            AlarmEventType.rang,
          ),
        );
        expect(feature.lastSyncIssue?.reason, 'exact_alarm_not_allowed');
      },
    );
  });

  group('HardAlarmCoordinator resilience', () {
    test(
      'reconcileAll aggregates sync issues from both alarms and medications',
      () async {
        final clock = FakeClock(mon0600);
        final delegate = FakeAlarmScheduler(clock);
        final reminderRepo = InMemoryReminderRepository();
        final medRepo = InMemoryMedRepository();

        final alarm = await AlarmFeature(
          reminderRepo,
          clock,
        ).create(title: 'Alarm A', timeOfDayMinutes: 7 * 60);
        final med = await MedFeature(medRepo, clock).create(
          name: 'Med B',
          dosage: '1 pill',
          scheduleMinutesOfDay: const [8 * 60],
        );

        final scheduler = _SelectiveRefusingAlarmScheduler(
          delegate,
          refusalFor: (_) => 'exact_alarm_not_allowed',
        );
        final coordinator = HardAlarmCoordinator(
          alarms: AlarmFeature(reminderRepo, clock, alarmScheduler: scheduler),
          meds: MedFeature(medRepo, clock, alarmScheduler: scheduler),
          scheduler: scheduler,
        );

        final issues = await coordinator.reconcileAll();
        expect(issues.map((i) => i.nativeAlarmId).toSet(), {
          AlarmFeature.nativeAlarmIdFor(alarm.id),
          MedFeature.nativeAlarmIdForDose(med.id, 0),
        });
      },
    );

    test(
      'catches async handler errors via onError, keeps listening, and drains on dispose',
      () async {
        final clock = FakeClock(mon0600);
        final scheduler = FakeAlarmScheduler(clock);
        final reminderRepo = _ThrowingOnceReminderRepository();
        final medRepo = InMemoryMedRepository();

        final alarms = AlarmFeature(
          reminderRepo,
          clock,
          alarmScheduler: scheduler,
        );
        final meds = MedFeature(medRepo, clock, alarmScheduler: scheduler);
        final alarm = await alarms.create(
          title: 'Resilient alarm',
          timeOfDayMinutes: 6 * 60 + 30,
        );
        final nativeId = AlarmFeature.nativeAlarmIdFor(alarm.id);

        final caughtErrors = <Object>[];
        final coordinator = HardAlarmCoordinator(
          alarms: alarms,
          meds: meds,
          scheduler: scheduler,
          onError: (error, _) => caughtErrors.add(error),
        );
        coordinator.startListening();

        // First event throws inside repository; must not become an unhandled zone error.
        // Second event blocks on a gate so we prove dispose() awaits in-flight work.
        final gate = Completer<void>();
        clock.advance(const Duration(minutes: 30)); // 06:30
        reminderRepo.shouldThrowOnGetById = true;
        reminderRepo.secondEventGate = gate;
        scheduler.fire(nativeId);
        scheduler.stop(nativeId);

        // Let the broadcast stream deliver both events into the coordinator's chain.
        await Future<void>.delayed(Duration.zero);

        var disposed = false;
        final disposeFuture = coordinator.dispose().then((_) {
          disposed = true;
        });
        await Future<void>.delayed(Duration.zero);
        expect(disposed, isFalse);

        // Unblock the in-flight second event; dispose() now completes cleanly.
        gate.complete();
        await disposeFuture;
        expect(disposed, isTrue);

        expect(caughtErrors, hasLength(1));
        expect(caughtErrors.first, isA<StateError>());

        final latest = await reminderRepo.getLatestInstance(alarm.id);
        expect(latest, isNotNull);
        expect(latest!.status, ReminderInstanceStatus.acted);
      },
    );
  });
}
