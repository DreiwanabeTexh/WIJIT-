import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/db/data_maintenance_service.dart';
import 'package:wijit/data/db/wijit_database.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/medication.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/wijit_data.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  tearDownAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
  });

  test(
    'pruneHistory removes old resolved history while preserving active and recent rows',
    () async {
      final now = DateTime(2026, 11, 25, 12, 0);
      final db = WijitDatabase.inMemory();
      addTearDown(db.close);
      final data = WijitData.fromDatabase(db);
      final service = DataMaintenanceService(db);

      final reminder = await data.reminders.create(
        ReminderDraft(
          title: 'Water',
          kind: ReminderKind.water,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.interval,
          intervalMinutes: 60,
          createdAt: now.subtract(const Duration(days: 60)),
        ),
      );

      // 1. Old acted instance (> 30 days) -> should be pruned.
      await data.reminders.createInstance(
        ReminderInstanceDraft(
          reminderId: reminder.id,
          scheduledFor: now.subtract(const Duration(days: 45)),
          status: ReminderInstanceStatus.acted,
          actedAt: now.subtract(const Duration(days: 45)),
          updatedAt: now.subtract(const Duration(days: 45)),
        ),
      );
      // 2. Old pending instance (> 30 days) -> active, must NOT be pruned.
      await data.reminders.createInstance(
        ReminderInstanceDraft(
          reminderId: reminder.id,
          scheduledFor: now.subtract(const Duration(days: 40)),
          status: ReminderInstanceStatus.pending,
          updatedAt: now.subtract(const Duration(days: 40)),
        ),
      );
      // 3. Recent acted instance (5 days ago) -> within retention, keep.
      await data.reminders.createInstance(
        ReminderInstanceDraft(
          reminderId: reminder.id,
          scheduledFor: now.subtract(const Duration(days: 5)),
          status: ReminderInstanceStatus.acted,
          actedAt: now.subtract(const Duration(days: 5)),
          updatedAt: now.subtract(const Duration(days: 5)),
        ),
      );

      // Deferred queue rows:
      // - old dismissed (> 14 days) -> prune
      final oldDismissed = await data.deferredQueue.enqueue(
        DeferredNudgeDraft(
          reminderId: reminder.id,
          title: 'Water',
          reason: SuppressionReason.game,
          queuedAt: now.subtract(const Duration(days: 20)),
        ),
      );
      await data.deferredQueue.dismiss(oldDismissed.id);

      // - expired queued row -> prune
      await data.deferredQueue.enqueue(
        DeferredNudgeDraft(
          reminderId: reminder.id,
          title: 'Stretch',
          reason: SuppressionReason.call,
          queuedAt: now.subtract(const Duration(hours: 6)),
          expiresAt: now.subtract(const Duration(hours: 1)),
        ),
      );

      // - active queued row -> keep
      await data.deferredQueue.enqueue(
        DeferredNudgeDraft(
          reminderId: reminder.id,
          title: 'Water now',
          reason: SuppressionReason.game,
          queuedAt: now.subtract(const Duration(minutes: 10)),
        ),
      );

      // Med dose logs: one > 90 days (prune), one 10 days ago (keep).
      final med = await data.meds.create(
        MedicationDraft(
          name: 'Vitamin C',
          dosage: '500 mg',
          scheduleMinutesOfDay: const [480],
          createdAt: now.subtract(const Duration(days: 120)),
        ),
      );
      final oldLogMicros = now
          .subtract(const Duration(days: 100))
          .microsecondsSinceEpoch;
      final recentLogMicros = now
          .subtract(const Duration(days: 10))
          .microsecondsSinceEpoch;
      await db.customStatement(
        'INSERT INTO med_dose_logs (med_id, dose_index, scheduled_for_micros, taken_at_micros) '
        'VALUES (${med.id}, 0, $oldLogMicros, $oldLogMicros);',
      );
      await db.customStatement(
        'INSERT INTO med_dose_logs (med_id, dose_index, scheduled_for_micros, taken_at_micros) '
        'VALUES (${med.id}, 0, $recentLogMicros, $recentLogMicros);',
      );

      final result = await service.pruneHistory(now: now);

      expect(result.reminderInstancesDeleted, 1);
      expect(result.deferredNudgesDeleted, 2);
      expect(result.medDoseLogsDeleted, 1);
      expect(result.totalDeleted, 4);

      final remainingInstances = await db
          .customSelect('SELECT COUNT(*) AS c FROM reminder_instances')
          .getSingle();
      expect(remainingInstances.read<int>('c'), 2);

      final remainingDeferred = await data.deferredQueue.getPending(now: now);
      expect(remainingDeferred.map((n) => n.title), ['Water now']);

      final remainingLogs = await db
          .customSelect('SELECT COUNT(*) AS c FROM med_dose_logs')
          .getSingle();
      expect(remainingLogs.read<int>('c'), 1);
    },
  );

  test(
    'checkHealth reports ok integrity and runs WAL checkpoint on file-backed DB',
    () async {
      final dir = await Directory.systemTemp.createTemp('wijit_health_');
      addTearDown(() async {
        if (await dir.exists()) await dir.delete(recursive: true);
      });
      final dbFile = File('${dir.path}${Platform.pathSeparator}wijit.sqlite');

      final fileDb = WijitDatabase.forFile(dbFile);
      addTearDown(fileDb.close);
      final fileReport = await DataMaintenanceService(fileDb).checkHealth();
      expect(fileReport.isHealthy, isTrue);
      expect(fileReport.integrityMessage, 'ok');
      expect(fileReport.walCheckpointPerformed, isTrue);

      final memDb = WijitDatabase.inMemory();
      addTearDown(memDb.close);
      final memReport = await DataMaintenanceService(memDb).checkHealth();
      expect(memReport.isHealthy, isTrue);
      expect(memReport.walCheckpointPerformed, isFalse);
    },
  );
}
