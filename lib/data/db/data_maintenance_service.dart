import 'package:drift/drift.dart';

import '../models/deferred_nudge.dart';
import '../models/reminder.dart';
import 'db_codecs.dart';
import 'wijit_database.dart';

/// Row counts removed by [DataMaintenanceService.pruneHistory].
class MaintenancePruneResult {
  const MaintenancePruneResult({
    required this.reminderInstancesDeleted,
    required this.deferredNudgesDeleted,
    required this.medDoseLogsDeleted,
  });

  final int reminderInstancesDeleted;
  final int deferredNudgesDeleted;
  final int medDoseLogsDeleted;

  int get totalDeleted =>
      reminderInstancesDeleted + deferredNudgesDeleted + medDoseLogsDeleted;
}

/// Result of [DataMaintenanceService.checkHealth].
class DatabaseHealthReport {
  const DatabaseHealthReport({
    required this.isHealthy,
    required this.integrityMessage,
    required this.walCheckpointPerformed,
  });

  final bool isHealthy;
  final String integrityMessage;
  final bool walCheckpointPerformed;
}

/// Local SQLite maintenance utility keeping WAL size and historical tables
/// bounded across months of daily use (Spec 001 hardening). Pure Dart.
class DataMaintenanceService {
  DataMaintenanceService(this._db);

  final WijitDatabase _db;

  /// Prunes expired or aged historical rows while keeping active pending /
  /// snoozed items untouched.
  Future<MaintenancePruneResult> pruneHistory({
    required DateTime now,
    Duration instanceRetention = const Duration(days: 30),
    Duration deferredRetention = const Duration(days: 14),
    Duration medDoseLogRetention = const Duration(days: 90),
  }) {
    final nowMicros = encodeDateTime(now);
    final instanceCutoff = encodeDateTime(now.subtract(instanceRetention));
    final deferredCutoff = encodeDateTime(now.subtract(deferredRetention));
    final medLogCutoff = encodeDateTime(now.subtract(medDoseLogRetention));

    return _db.transaction(() async {
      final deletedInstances =
          await (_db.delete(_db.reminderInstances)..where(
                (t) =>
                    t.status.isNotIn([
                      ReminderInstanceStatus.pending.name,
                      ReminderInstanceStatus.snoozed.name,
                    ]) &
                    t.updatedAtMicros.isSmallerThanValue(instanceCutoff),
              ))
              .go();

      final deletedDeferred =
          await (_db.delete(_db.deferredQueue)..where(
                (t) =>
                    (t.status.equals(DeferredNudgeStatus.queued.name).not() &
                        t.queuedAtMicros.isSmallerThanValue(deferredCutoff)) |
                    (t.status.equals(DeferredNudgeStatus.queued.name) &
                        t.expiresAtMicros.isNotNull() &
                        t.expiresAtMicros.isSmallerOrEqualValue(nowMicros)),
              ))
              .go();

      final deletedMedLogs = await (_db.delete(
        _db.medDoseLogs,
      )..where((t) => t.takenAtMicros.isSmallerThanValue(medLogCutoff))).go();

      return MaintenancePruneResult(
        reminderInstancesDeleted: deletedInstances,
        deferredNudgesDeleted: deletedDeferred,
        medDoseLogsDeleted: deletedMedLogs,
      );
    });
  }

  /// Runs SQLite `PRAGMA integrity_check` and, when WAL mode is active, a safe
  /// non-blocking `PRAGMA wal_checkpoint(PASSIVE)`.
  Future<DatabaseHealthReport> checkHealth() async {
    final rows = await _db.customSelect('PRAGMA integrity_check').get();
    final message = rows.isEmpty
        ? 'unknown'
        : rows.map((r) => r.read<String>('integrity_check')).join('; ');
    final healthy = message.toLowerCase() == 'ok';

    var checkpointed = false;
    if (_db.enableWal) {
      await _db.customSelect('PRAGMA wal_checkpoint(PASSIVE)').get();
      checkpointed = true;
    }

    return DatabaseHealthReport(
      isHealthy: healthy,
      integrityMessage: message,
      walCheckpointPerformed: checkpointed,
    );
  }
}
