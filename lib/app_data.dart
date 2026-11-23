import 'package:flutter/foundation.dart' show debugPrint;

import 'data/db/local_database_opener.dart';
import 'data/db/wijit_database.dart';
import 'data/features/alarm_feature.dart';
import 'data/features/due_items_aggregator.dart';
import 'data/features/med_feature.dart';
import 'data/wijit_data.dart';
import 'domain/clock.dart';
import 'platform/alarm_scheduler.dart';
import 'platform/method_channel_alarm_scheduler.dart';

/// The app's local data plus the helper that keeps hard alarms and medication doses armed.
class AppData {
  AppData({required this.data, required this.alarms, required this.meds, required this.coordinator});

  final WijitData data;
  final AlarmFeature alarms;
  final MedFeature meds;
  final HardAlarmCoordinator coordinator;
}

/// Shared start-up for BOTH Flutter engines (`main()` and `backgroundMain()`):
/// opens the one WAL database, seeds the defaults on the very first run, re-arms every stored
/// hard alarm and medication dose with the native scheduler, and keeps them armed whenever one
/// rings. Everything is idempotent, so running it in two engines is safe.
///
/// Returns null (and logs) if the database cannot be opened, so a storage problem never stops the
/// overlay or the permission screens from working. Never logs record contents (privacy).
Future<AppData?> openAppData({
  Future<WijitDatabase> Function()? open,
  AlarmScheduler? scheduler,
  Clock clock = const SystemClock(),
}) async {
  try {
    final db = await (open ?? openLocalWijitDatabase)();
    final data = WijitData.fromDatabase(db);
    await data.seedDefaultsIfFirstRun(clock.now());

    final alarmScheduler = scheduler ?? MethodChannelAlarmScheduler();
    final alarms = AlarmFeature(data.reminders, clock, alarmScheduler: alarmScheduler);
    final meds = MedFeature(data.meds, clock, alarmScheduler: alarmScheduler);
    final coordinator = HardAlarmCoordinator(alarms: alarms, meds: meds, scheduler: alarmScheduler);
    await coordinator.reconcileAll();
    coordinator.startListening();
    return AppData(data: data, alarms: alarms, meds: meds, coordinator: coordinator);
  } catch (e) {
    debugPrint('APP_DATA_UNAVAILABLE ${e.runtimeType}');
    return null;
  }
}
