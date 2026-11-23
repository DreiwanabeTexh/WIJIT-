import '../../domain/clock.dart';
import '../../platform/alarm_event.dart';
import '../../platform/alarm_request.dart';
import '../../platform/alarm_scheduler.dart';
import '../models/medication.dart';
import '../repositories/med_repository.dart';
import 'schedule_math.dart';

/// A specific untaken medication dose that is currently due (Spec 008).
class DueMedicationDose {
  const DueMedicationDose({
    required this.medication,
    required this.doseIndex,
    required this.scheduledFor,
  });

  final Medication medication;
  final int doseIndex;
  final DateTime scheduledFor;

  @override
  bool operator ==(Object other) =>
      other is DueMedicationDose &&
      other.medication == medication &&
      other.doseIndex == doseIndex &&
      other.scheduledFor == scheduledFor;

  @override
  int get hashCode => Object.hash(medication, doseIndex, scheduledFor);

  @override
  String toString() =>
      'DueMedicationDose(${medication.name}, dose#$doseIndex @ $scheduledFor)';
}

/// Pure-Dart feature logic for Medications (Spec 008), supporting multi-dose
/// due windows, `markTaken` deduplication, and Spec 012 [AlarmScheduler] sync.
class MedFeature {
  MedFeature(this._repo, this._clock, {AlarmScheduler? alarmScheduler})
    : _scheduler = alarmScheduler;

  /// Disjoint native ID base for medication doses (alarms use 100000..199999).
  static const int medIdBase = 200000;
  static const int maxDosesPerMed = 100;

  static int nativeAlarmIdForDose(int medId, int doseIndex) {
    if (doseIndex < 0 || doseIndex >= maxDosesPerMed) {
      throw ArgumentError.value(
        doseIndex,
        'doseIndex',
        'must be in 0..${maxDosesPerMed - 1}',
      );
    }
    return medIdBase + medId * maxDosesPerMed + doseIndex;
  }

  static ({int medId, int doseIndex})? decodeNativeAlarmId(int nativeId) {
    if (nativeId < medIdBase) return null;
    final offset = nativeId - medIdBase;
    final medId = offset ~/ maxDosesPerMed;
    final doseIndex = offset % maxDosesPerMed;
    if (medId <= 0) return null;
    return (medId: medId, doseIndex: doseIndex);
  }

  final MedRepository _repo;
  final Clock _clock;
  final AlarmScheduler? _scheduler;

  Future<List<Medication>> listAll() => _repo.getAll();

  Future<Medication> create({
    required String name,
    required String dosage,
    required List<int> scheduleMinutesOfDay,
    Set<int> repeatDays = const {},
    String notes = '',
    bool enabled = true,
  }) async {
    final created = await _repo.create(
      MedicationDraft(
        name: name,
        dosage: dosage,
        notes: notes,
        scheduleMinutesOfDay: scheduleMinutesOfDay,
        repeatDays: repeatDays,
        enabled: enabled,
        createdAt: _clock.now(),
      ),
    );
    await _syncNativeDoses(created, previousDoseCount: 0);
    return created;
  }

  Future<void> edit(Medication medication) async {
    final previous = await _repo.getById(medication.id);
    await _repo.update(medication);
    await _syncNativeDoses(
      medication,
      previousDoseCount: previous?.scheduleMinutesOfDay.length ?? 0,
    );
  }

  Future<void> setEnabled(int id, bool enabled) async {
    await _repo.setEnabled(id, enabled, updatedAt: _clock.now());
    final updated = await _repo.getById(id);
    if (updated != null) {
      await _syncNativeDoses(
        updated,
        previousDoseCount: updated.scheduleMinutesOfDay.length,
      );
    }
  }

  Future<void> markTaken(int id) => _repo.markTaken(id, _clock.now());

  Future<void> delete(int id) async {
    final existing = await _repo.getById(id);
    if (existing != null && _scheduler != null) {
      for (var i = 0; i < existing.scheduleMinutesOfDay.length; i++) {
        await _scheduler.cancel(nativeAlarmIdForDose(id, i));
      }
    }
    await _repo.delete(id);
  }

  /// Enabled medication doses whose most recent occurrence falls within
  /// `[now - window, now]` and has not been marked taken since that dose time.
  Future<List<DueMedicationDose>> getDue({
    Duration window = const Duration(minutes: 60),
  }) async {
    final now = _clock.now();
    final meds = await _repo.getEnabled();
    final due = <DueMedicationDose>[];

    for (final med in meds) {
      for (var i = 0; i < med.scheduleMinutesOfDay.length; i++) {
        final scheduled = mostRecentDailyOrWeeklyOccurrence(
          timeOfDayMinutes: med.scheduleMinutesOfDay[i],
          repeatDays: med.repeatDays,
          atOrBefore: now,
        );
        if (scheduled == null || now.difference(scheduled) > window) continue;
        final alreadyTaken =
            med.lastTakenAt != null && !med.lastTakenAt!.isBefore(scheduled);
        if (alreadyTaken) continue;
        due.add(
          DueMedicationDose(
            medication: med,
            doseIndex: i,
            scheduledFor: scheduled,
          ),
        );
      }
    }
    due.sort((a, b) {
      final cmp = a.scheduledFor.compareTo(b.scheduledFor);
      if (cmp != 0) return cmp;
      final medCmp = a.medication.id.compareTo(b.medication.id);
      return medCmp != 0 ? medCmp : a.doseIndex.compareTo(b.doseIndex);
    });
    return List<DueMedicationDose>.unmodifiable(due);
  }

  /// Re-arms the next occurrence for the specific dose that just rang.
  Future<void> handleAlarmEvent(AlarmEvent event) async {
    if (event.type != AlarmEventType.rang) return;
    final decoded = decodeNativeAlarmId(event.id);
    if (decoded == null) return;
    final med = await _repo.getById(decoded.medId);
    if (med == null || !med.enabled) return;
    if (decoded.doseIndex >= med.scheduleMinutesOfDay.length) return;
    await _scheduleSingleDose(med, decoded.doseIndex);
  }

  /// Re-arms every enabled medication dose and cancels orphaned med alarms.
  Future<void> reconcileAll() async {
    final scheduler = _scheduler;
    if (scheduler == null) return;

    final meds = await _repo.getEnabled();
    final activeIds = <int>{};
    for (final med in meds) {
      for (var i = 0; i < med.scheduleMinutesOfDay.length; i++) {
        activeIds.add(nativeAlarmIdForDose(med.id, i));
        await _scheduleSingleDose(med, i);
      }
    }

    final pending = await scheduler.pending();
    for (final req in pending) {
      if (req.id >= medIdBase && !activeIds.contains(req.id)) {
        await scheduler.cancel(req.id);
      }
    }
  }

  Future<void> _syncNativeDoses(
    Medication med, {
    required int previousDoseCount,
  }) async {
    final scheduler = _scheduler;
    if (scheduler == null) return;

    final currentCount = med.scheduleMinutesOfDay.length;
    if (!med.enabled) {
      final countToCancel = previousDoseCount > currentCount
          ? previousDoseCount
          : currentCount;
      for (var i = 0; i < countToCancel; i++) {
        await scheduler.cancel(nativeAlarmIdForDose(med.id, i));
      }
      return;
    }

    for (var i = 0; i < currentCount; i++) {
      await _scheduleSingleDose(med, i);
    }
    for (var i = currentCount; i < previousDoseCount; i++) {
      await scheduler.cancel(nativeAlarmIdForDose(med.id, i));
    }
  }

  Future<void> _scheduleSingleDose(Medication med, int doseIndex) async {
    final scheduler = _scheduler;
    if (scheduler == null) return;
    final nextAt = nextDailyOrWeeklyOccurrence(
      timeOfDayMinutes: med.scheduleMinutesOfDay[doseIndex],
      repeatDays: med.repeatDays,
      after: _clock.now(),
    );
    final message = med.notes.isNotEmpty
        ? '${med.dosage} · ${med.notes}'
        : med.dosage;
    await scheduler.schedule(
      AlarmRequest(
        id: nativeAlarmIdForDose(med.id, doseIndex),
        at: nextAt,
        title: med.name,
        message: message,
        kind: AlarmKind.medication,
      ),
    );
  }
}
