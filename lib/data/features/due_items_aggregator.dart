import 'dart:async';

import '../../domain/clock.dart';
import '../../platform/alarm_event.dart';
import '../../platform/alarm_scheduler.dart';
import '../models/reminder.dart';
import '../models/schedule_event.dart';
import '../models/timer_entry.dart';
import 'alarm_feature.dart';
import 'event_feature.dart';
import 'med_feature.dart';
import 'timer_feature.dart';

/// Unified point-in-time summary of everything due across WIJIT's time-based
/// features (Spec 008). Pure Dart (Constitution II).
class DueItemsSnapshot {
  DueItemsSnapshot({
    required this.checkedAt,
    required List<Reminder> dueAlarms,
    required List<TimerEntry> dueTimers,
    required List<DueMedicationDose> dueMedDoses,
    required List<ScheduleEvent> dueEvents,
  }) : dueAlarms = List<Reminder>.unmodifiable(dueAlarms),
       dueTimers = List<TimerEntry>.unmodifiable(dueTimers),
       dueMedDoses = List<DueMedicationDose>.unmodifiable(dueMedDoses),
       dueEvents = List<ScheduleEvent>.unmodifiable(dueEvents);

  final DateTime checkedAt;
  final List<Reminder> dueAlarms;
  final List<TimerEntry> dueTimers;
  final List<DueMedicationDose> dueMedDoses;
  final List<ScheduleEvent> dueEvents;

  int get totalCount =>
      dueAlarms.length +
      dueTimers.length +
      dueMedDoses.length +
      dueEvents.length;

  bool get isEmpty => totalCount == 0;
}

/// Aggregates "what is due right now" across alarms, timers, medications, and
/// events (including birthdays).
class FeatureDueChecker {
  FeatureDueChecker({
    required AlarmFeature alarms,
    required TimerFeature timers,
    required MedFeature meds,
    required EventFeature events,
    required Clock clock,
  }) : _alarmFeature = alarms,
       _timerFeature = timers,
       _medFeature = meds,
       _eventFeature = events,
       _clockSource = clock;

  final AlarmFeature _alarmFeature;
  final TimerFeature _timerFeature;
  final MedFeature _medFeature;
  final EventFeature _eventFeature;
  final Clock _clockSource;

  Future<DueItemsSnapshot> checkDue({
    Duration alarmGraceWindow = const Duration(minutes: 15),
    Duration medDoseWindow = const Duration(minutes: 60),
  }) async {
    final now = _clockSource.now();
    final dueAlarms = await _alarmFeature.getDue(graceWindow: alarmGraceWindow);
    final dueTimers = await _timerFeature.getDue();
    final dueMedDoses = await _medFeature.getDue(window: medDoseWindow);
    final dueEvents = await _eventFeature.getDue();
    return DueItemsSnapshot(
      checkedAt: now,
      dueAlarms: dueAlarms,
      dueTimers: dueTimers,
      dueMedDoses: dueMedDoses,
      dueEvents: dueEvents,
    );
  }
}

/// Keeps repeating hard alarms and medication doses synchronized with Dev 1's
/// one-shot Spec 012 [AlarmScheduler] on startup and whenever an alarm rings.
class HardAlarmCoordinator {
  HardAlarmCoordinator({
    required AlarmFeature alarms,
    required MedFeature meds,
    required AlarmScheduler scheduler,
  }) : _alarmFeature = alarms,
       _medFeature = meds,
       _alarmScheduler = scheduler;

  final AlarmFeature _alarmFeature;
  final MedFeature _medFeature;
  final AlarmScheduler _alarmScheduler;
  StreamSubscription<AlarmEvent>? _sub;

  void startListening() {
    _sub ??= _alarmScheduler.events.listen((event) {
      _alarmFeature.handleAlarmEvent(event);
      _medFeature.handleAlarmEvent(event);
    });
  }

  Future<void> reconcileAll() async {
    await _alarmFeature.reconcileAll();
    await _medFeature.reconcileAll();
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
