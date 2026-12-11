import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/app_settings.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/quiet_app.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/repositories/deferred_queue_repository.dart';
import 'package:wijit/data/repositories/quiet_apps_repository.dart';
import 'package:wijit/data/repositories/reminder_repository.dart';
import 'package:wijit/data/repositories/settings_repository.dart';
import 'package:wijit/platform/overlay_request.dart';

/// Shared contract suite run against both `InMemoryReminderRepository` (CP1)
/// and `DriftReminderRepository` (CP2).
void runReminderRepositoryContractTests(
  Future<ReminderRepository> Function() createRepo,
) {
  final t0 = DateTime(2026, 11, 22, 8, 0);
  final t1 = DateTime(2026, 11, 22, 9, 0);
  final t2 = DateTime(2026, 11, 22, 10, 0);

  group('ReminderRepository contract', () {
    test(
      'creates, reads, filters by kind/enabled, updates and deletes',
      () async {
        final repo = await createRepo();

        final water = await repo.create(
          ReminderDraft(
            title: 'Drink water',
            message: 'Had some water lately?',
            kind: ReminderKind.water,
            priority: ReminderPriority.soft,
            scheduleType: ReminderScheduleType.interval,
            intervalMinutes: 60,
            createdAt: t0,
          ),
        );
        final alarm = await repo.create(
          ReminderDraft(
            title: 'Morning alarm',
            kind: ReminderKind.alarm,
            priority: ReminderPriority.hard,
            scheduleType: ReminderScheduleType.dailyTime,
            timeOfDayMinutes: 420,
            enabled: false,
            createdAt: t0,
          ),
        );

        expect(water.id, greaterThan(0));
        expect(alarm.id, isNot(water.id));
        expect(await repo.getById(water.id), water);
        expect(await repo.getById(9999), isNull);
        expect(await repo.getAll(), hasLength(2));
        expect(await repo.getEnabled(), [water]);
        expect(await repo.getByKind(ReminderKind.alarm), [alarm]);

        await repo.setEnabled(alarm.id, true, updatedAt: t1);
        final enabledAlarm = await repo.getById(alarm.id);
        expect(enabledAlarm?.enabled, isTrue);
        expect(enabledAlarm?.updatedAt, t1);
        expect(await repo.getEnabled(), hasLength(2));

        final editedWater = water.copyWith(intervalMinutes: 45, updatedAt: t2);
        await repo.update(editedWater);
        expect(await repo.getById(water.id), editedWater);

        expect(
          () => repo.update(editedWater.copyWith(id: 9999)),
          throwsStateError,
        );

        await repo.delete(water.id);
        expect(await repo.getById(water.id), isNull);
        // Deleting missing ID is a safe no-op.
        await repo.delete(water.id);
      },
    );

    test(
      'manages reminder instances, due queries, snooze and cascade delete',
      () async {
        final repo = await createRepo();

        final r1 = await repo.create(
          ReminderDraft(
            title: 'Stretch',
            kind: ReminderKind.stretch,
            priority: ReminderPriority.soft,
            scheduleType: ReminderScheduleType.interval,
            intervalMinutes: 45,
            createdAt: t0,
          ),
        );

        final duePending = await repo.createInstance(
          ReminderInstanceDraft(
            reminderId: r1.id,
            scheduledFor: t0,
            updatedAt: t0,
          ),
        );
        final futurePending = await repo.createInstance(
          ReminderInstanceDraft(
            reminderId: r1.id,
            scheduledFor: t2,
            updatedAt: t0,
          ),
        );
        final snoozedNow = await repo.createInstance(
          ReminderInstanceDraft(
            reminderId: r1.id,
            scheduledFor: t0,
            status: ReminderInstanceStatus.snoozed,
            snoozedUntil: t1,
            updatedAt: t0,
          ),
        );
        final acted = await repo.createInstance(
          ReminderInstanceDraft(
            reminderId: r1.id,
            scheduledFor: t0,
            status: ReminderInstanceStatus.acted,
            actedAt: t0,
            updatedAt: t0,
          ),
        );

        expect(acted.status, ReminderInstanceStatus.acted);
        expect(await repo.getLatestInstance(r1.id), futurePending);
        expect(await repo.getLatestInstance(9999), isNull);

        // At t0: only duePending is due (snoozedNow is due at t1, futurePending at t2)
        expect(await repo.getDueInstances(t0), [duePending]);

        // At t1: duePending (t0) then snoozedNow (t1), sorted ascending
        expect(await repo.getDueInstances(t1), [duePending, snoozedNow]);

        // Transition duePending to acted -> no longer due
        await repo.updateInstanceStatus(
          duePending.id,
          ReminderInstanceStatus.acted,
          actedAt: t1,
          updatedAt: t1,
        );
        expect(await repo.getDueInstances(t1), [snoozedNow]);

        // Deleting the reminder cascades its instances
        await repo.delete(r1.id);
        expect(await repo.getDueInstances(t2), isEmpty);
        expect(await repo.getLatestInstance(r1.id), isNull);
      },
    );

    test('getActedSince lists done instances from a time on (D47)', () async {
      final repo = await createRepo();
      final r = await repo.create(
        ReminderDraft(
          title: 'Water',
          kind: ReminderKind.water,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 60,
          createdAt: t0,
        ),
      );
      Future<ReminderInstance> add(
        ReminderInstanceStatus status, {
        DateTime? actedAt,
      }) => repo.createInstance(
        ReminderInstanceDraft(
          reminderId: r.id,
          scheduledFor: t0,
          status: status,
          actedAt: actedAt,
          updatedAt: t0,
        ),
      );
      final early = await add(ReminderInstanceStatus.acted, actedAt: t0);
      final onTime = await add(ReminderInstanceStatus.acted, actedAt: t1);
      final later = await add(ReminderInstanceStatus.acted, actedAt: t2);
      await add(ReminderInstanceStatus.dismissed);
      await add(ReminderInstanceStatus.pending);

      expect(await repo.getActedSince(t1), unorderedEquals([onTime, later]));
      expect(await repo.getActedSince(t0), hasLength(3));
      expect(early.status, ReminderInstanceStatus.acted);
    });

    test('deleteInstancesForReminder clears only that reminder', () async {
      final repo = await createRepo();
      final r1 = await repo.create(
        ReminderDraft(
          title: 'Water',
          kind: ReminderKind.water,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 30,
          createdAt: t0,
        ),
      );
      final r2 = await repo.create(
        ReminderDraft(
          title: 'Stretch',
          kind: ReminderKind.stretch,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 45,
          createdAt: t0,
        ),
      );
      await repo.createInstance(
        ReminderInstanceDraft(
          reminderId: r1.id,
          scheduledFor: t0,
          updatedAt: t0,
        ),
      );
      final kept = await repo.createInstance(
        ReminderInstanceDraft(
          reminderId: r2.id,
          scheduledFor: t0,
          updatedAt: t0,
        ),
      );

      await repo.deleteInstancesForReminder(r1.id);
      expect(await repo.getDueInstances(t1), [kept]);
    });
  });
}

/// Shared contract suite run against both `InMemoryDeferredQueueRepository`
/// and `DriftDeferredQueueRepository`.
void runDeferredQueueRepositoryContractTests(
  Future<DeferredQueueRepository> Function() createRepo,
) {
  final t0 = DateTime(2026, 11, 22, 14, 0);
  final t1 = DateTime(2026, 11, 22, 14, 15);
  final t2 = DateTime(2026, 11, 22, 15, 0);
  final t3 = DateTime(2026, 11, 22, 16, 0);

  group('DeferredQueueRepository contract', () {
    test(
      'enqueues FIFO, filters expired items, resurfaces, dismisses and purges',
      () async {
        final repo = await createRepo();

        final n1 = await repo.enqueue(
          DeferredNudgeDraft(
            reminderId: 1,
            title: 'Water',
            message: 'Sip water',
            reason: SuppressionReason.game,
            queuedAt: t0,
            expiresAt: t2,
          ),
        );
        final n2 = await repo.enqueue(
          DeferredNudgeDraft(
            reminderId: 2,
            title: 'Stretch',
            message: 'Stand up for a bit',
            reason: SuppressionReason.call,
            queuedAt: t1,
          ),
        );

        expect(await repo.getPending(now: t1), [n1, n2]);
        expect(await repo.peekNext(now: t1), n1);
        expect(await repo.countPending(now: t1), 2);

        // At t2, n1 has expired (expiresAt <= now)
        expect(await repo.getPending(now: t2), [n2]);
        expect(await repo.peekNext(now: t2), n2);
        expect(await repo.countPending(now: t2), 1);

        // Purge removes n1 and returns 1
        expect(await repo.purgeExpired(t2), 1);
        expect(await repo.purgeExpired(t2), 0);

        // Resurface n2 -> pending becomes empty
        await repo.markResurfaced(n2.id, t3);
        expect(await repo.getPending(now: t3), isEmpty);
        expect(await repo.peekNext(now: t3), isNull);
      },
    );

    test('dismiss and clearPending remove queued items safely', () async {
      final repo = await createRepo();

      final a = await repo.enqueue(
        DeferredNudgeDraft(
          reminderId: 1,
          title: 'Water',
          reason: SuppressionReason.dnd,
          queuedAt: t0,
        ),
      );
      final b = await repo.enqueue(
        DeferredNudgeDraft(
          reminderId: 2,
          title: 'Bedtime',
          reason: SuppressionReason.quietApp,
          queuedAt: t1,
        ),
      );

      await repo.dismiss(a.id);
      await repo.dismiss(9999); // safe no-op
      expect(await repo.getPending(), [b]);

      await repo.clearPending();
      expect(await repo.getPending(), isEmpty);
      expect(await repo.countPending(), 0);
    });
  });
}

/// Shared contract suite run against both `InMemoryQuietAppsRepository`
/// and `DriftQuietAppsRepository`.
void runQuietAppsRepositoryContractTests(
  Future<QuietAppsRepository> Function() createRepo,
) {
  final t0 = DateTime(2026, 11, 22, 10, 0);
  final t1 = DateTime(2026, 11, 22, 11, 0);

  group('QuietAppsRepository contract', () {
    test(
      'adds, upserts, sorts by display name, checks membership and removes',
      () async {
        final repo = await createRepo();

        await repo.add(
          QuietApp(
            packageName: 'com.zeta.game',
            displayName: 'Zeta Arena',
            addedAt: t0,
          ),
        );
        await repo.add(
          QuietApp(
            packageName: 'com.alpha.reader',
            displayName: 'Alpha Reader',
            addedAt: t0,
          ),
        );
        // Upsert existing package name updates displayName instead of duplicating
        await repo.add(
          QuietApp(
            packageName: 'com.zeta.game',
            displayName: 'Arena Legends',
            addedAt: t1,
          ),
        );

        final all = await repo.getAll();
        expect(all, hasLength(2));
        expect(all.map((a) => a.displayName).toList(), [
          'Alpha Reader',
          'Arena Legends',
        ]);
        expect(await repo.getPackageNames(), {
          'com.alpha.reader',
          'com.zeta.game',
        });
        expect(await repo.isQuietApp('com.zeta.game'), isTrue);
        expect(await repo.isQuietApp('com.other.app'), isFalse);

        await repo.remove('com.zeta.game');
        await repo.remove('com.nonexistent'); // safe no-op
        expect(await repo.isQuietApp('com.zeta.game'), isFalse);
        expect(await repo.getAll(), hasLength(1));
      },
    );
  });
}

/// Shared contract suite run against both `InMemorySettingsRepository`
/// and `DriftSettingsRepository`.
void runSettingsRepositoryContractTests(
  Future<SettingsRepository> Function() createRepo,
) {
  group('SettingsRepository contract', () {
    test(
      'returns defaults before save and persists updated settings',
      () async {
        final repo = await createRepo();

        expect(await repo.getSettings(), const AppSettings.defaults());

        final updated = AppSettings(
          overlayCorner: OverlayCorner.bottomLeft,
          retractSeconds: 12,
          defaultSnoozeMinutes: 15,
        );
        await repo.saveSettings(updated);
        expect(await repo.getSettings(), updated);
      },
    );
  });
}
