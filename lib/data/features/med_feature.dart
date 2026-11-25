import '../../domain/clock.dart';
import '../../platform/alarm_event.dart';
import '../../platform/alarm_request.dart';
import '../../platform/alarm_scheduler.dart';
import '../models/medication.dart';
import '../repositories/med_repository.dart';
import 'alarm_sync_issue.dart';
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

/// Daily medication adherence summary for one calendar date (SDG 3, Spec 008).
class DailyMedAdherence {
  DailyMedAdherence({
    required DateTime date,
    required this.scheduledDoses,
    required Map<int, Set<int>> takenDoseIndicesByMedId,
  }) : date = DateTime(date.year, date.month, date.day),
       takenDoseIndicesByMedId = Map<int, Set<int>>.unmodifiable({
         for (final entry in takenDoseIndicesByMedId.entries)
           entry.key: Set<int>.unmodifiable(entry.value),
       });

  final DateTime date;
  final int scheduledDoses;
  final Map<int, Set<int>> takenDoseIndicesByMedId;

  int get takenDoses => takenDoseIndicesByMedId.values.fold(
    0,
    (sum, indices) => sum + indices.length,
  );

  double get adherenceRatio =>
      scheduledDoses == 0 ? 1.0 : takenDoses / scheduledDoses;

  Set<int> takenIndicesFor(int medId) =>
      takenDoseIndicesByMedId[medId] ?? const {};
}

/// Pure-Dart feature logic for Medications (Spec 008), supporting multi-dose
/// due windows, `markTaken` deduplication, and Spec 012 [AlarmScheduler] sync.
class MedFeature {
  MedFeature(
    this._repo,
    this._clock, {
    AlarmScheduler? alarmScheduler,
    void Function(AlarmSyncIssue issue)? onSyncIssue,
  }) : _scheduler = alarmScheduler,
       _syncIssueCallback = onSyncIssue;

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
  final void Function(AlarmSyncIssue issue)? _syncIssueCallback;
  AlarmSyncIssue? _lastSyncIssue;

  /// The most recent non-fatal native scheduling refusal, cleared on the next
  /// clean sync or via [clearLastSyncIssue].
  AlarmSyncIssue? get lastSyncIssue => _lastSyncIssue;

  void clearLastSyncIssue() {
    _lastSyncIssue = null;
  }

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

  Future<void> markTaken(int id) async {
    final now = _clock.now();
    final med = await _repo.getById(id);
    if (med == null) {
      await _repo.markTaken(id, now);
      return;
    }

    int? bestIndex;
    DateTime? bestScheduled;
    for (var i = 0; i < med.scheduleMinutesOfDay.length; i++) {
      final recent = mostRecentDailyOrWeeklyOccurrence(
        timeOfDayMinutes: med.scheduleMinutesOfDay[i],
        repeatDays: med.repeatDays,
        atOrBefore: now,
      );
      if (recent != null &&
          (bestScheduled == null || recent.isAfter(bestScheduled))) {
        bestScheduled = recent;
        bestIndex = i;
      }
    }

    if (bestIndex != null && bestScheduled != null) {
      await _repo.recordDoseTaken(
        MedDoseLogDraft(
          medId: id,
          doseIndex: bestIndex,
          scheduledFor: bestScheduled,
          takenAt: now,
        ),
      );
      return;
    }
    await _repo.markTaken(id, now);
  }

  /// Logs a specific [doseIndex] for [medId] as taken and updates `lastTakenAt`.
  Future<MedDoseLog> markDoseTaken(
    int medId,
    int doseIndex, {
    DateTime? scheduledFor,
  }) async {
    final now = _clock.now();
    final med = await _repo.getById(medId);
    if (med == null) {
      throw StateError('Medication $medId does not exist');
    }
    if (doseIndex < 0 || doseIndex >= med.scheduleMinutesOfDay.length) {
      throw ArgumentError.value(
        doseIndex,
        'doseIndex',
        'must be in 0..${med.scheduleMinutesOfDay.length - 1}',
      );
    }

    final minutes = med.scheduleMinutesOfDay[doseIndex];
    final todayDose = DateTime(
      now.year,
      now.month,
      now.day,
      minutes ~/ 60,
      minutes % 60,
    );
    final appliesToday =
        med.repeatDays.isEmpty || med.repeatDays.contains(now.weekday);
    final effectiveScheduled =
        scheduledFor ??
        (appliesToday
            ? todayDose
            : mostRecentDailyOrWeeklyOccurrence(
                    timeOfDayMinutes: minutes,
                    repeatDays: med.repeatDays,
                    atOrBefore: now,
                  ) ??
                  todayDose);

    return _repo.recordDoseTaken(
      MedDoseLogDraft(
        medId: medId,
        doseIndex: doseIndex,
        scheduledFor: effectiveScheduled,
        takenAt: now,
      ),
    );
  }

  /// Next strictly future dose timestamp across all daily times of [med], or
  /// `null` if [med] is disabled.
  DateTime? nextDoseAt(Medication med, {DateTime? after}) {
    if (!med.enabled) return null;
    final ref = after ?? _clock.now();
    DateTime? earliest;
    for (final minutes in med.scheduleMinutesOfDay) {
      final candidate = nextDailyOrWeeklyOccurrence(
        timeOfDayMinutes: minutes,
        repeatDays: med.repeatDays,
        after: ref,
      );
      if (earliest == null || candidate.isBefore(earliest)) {
        earliest = candidate;
      }
    }
    return earliest;
  }

  /// Computes daily medication adherence for [day] (defaults to today via
  /// injected clock).
  Future<DailyMedAdherence> getDailyAdherence({DateTime? day}) async {
    final target = day ?? _clock.now();
    final dayStart = DateTime(target.year, target.month, target.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    final enabledMeds = await _repo.getEnabled();
    final scheduledById = <int, Medication>{};
    var totalScheduled = 0;
    for (final med in enabledMeds) {
      final scheduledToday =
          med.repeatDays.isEmpty || med.repeatDays.contains(dayStart.weekday);
      if (!scheduledToday) continue;
      scheduledById[med.id] = med;
      totalScheduled += med.scheduleMinutesOfDay.length;
    }

    final logs = await _repo.getDoseLogsBetween(dayStart, dayEnd);
    final takenByMed = <int, Set<int>>{};
    for (final log in logs) {
      final med = scheduledById[log.medId];
      if (med == null) continue;
      if (log.doseIndex < 0 ||
          log.doseIndex >= med.scheduleMinutesOfDay.length) {
        continue;
      }
      takenByMed.putIfAbsent(log.medId, () => <int>{}).add(log.doseIndex);
    }

    return DailyMedAdherence(
      date: dayStart,
      scheduledDoses: totalScheduled,
      takenDoseIndicesByMedId: takenByMed,
    );
  }

  Future<void> delete(int id) async {
    _lastSyncIssue = null;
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
    final windowLogs = await _repo.getDoseLogsBetween(
      now.subtract(window),
      now.add(const Duration(microseconds: 1)),
    );
    final due = <DueMedicationDose>[];

    for (final med in meds) {
      final medLogs = windowLogs.where((l) => l.medId == med.id).toList();
      for (var i = 0; i < med.scheduleMinutesOfDay.length; i++) {
        final scheduled = mostRecentDailyOrWeeklyOccurrence(
          timeOfDayMinutes: med.scheduleMinutesOfDay[i],
          repeatDays: med.repeatDays,
          atOrBefore: now,
        );
        if (scheduled == null || now.difference(scheduled) > window) continue;
        final loggedTaken = medLogs.any(
          (l) => l.doseIndex == i && l.scheduledFor == scheduled,
        );
        final legacyTaken =
            medLogs.isEmpty &&
            med.lastTakenAt != null &&
            !med.lastTakenAt!.isBefore(scheduled);
        if (loggedTaken || legacyTaken) continue;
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
  ///
  /// Non-fatal [AlarmRefused] errors are collected and returned without halting
  /// the remaining doses or medications.
  Future<List<AlarmSyncIssue>> reconcileAll() async {
    final scheduler = _scheduler;
    if (scheduler == null) return const [];

    _lastSyncIssue = null;
    final issues = <AlarmSyncIssue>[];
    final meds = await _repo.getEnabled();
    final activeIds = <int>{};
    for (final med in meds) {
      for (var i = 0; i < med.scheduleMinutesOfDay.length; i++) {
        activeIds.add(nativeAlarmIdForDose(med.id, i));
        final issue = await _scheduleSingleDose(
          med,
          i,
          clearPreviousOnSuccess: false,
        );
        if (issue != null) issues.add(issue);
      }
    }

    final pending = await scheduler.pending();
    for (final req in pending) {
      if (req.id >= medIdBase && !activeIds.contains(req.id)) {
        await scheduler.cancel(req.id);
      }
    }
    return List<AlarmSyncIssue>.unmodifiable(issues);
  }

  Future<void> _syncNativeDoses(
    Medication med, {
    required int previousDoseCount,
  }) async {
    final scheduler = _scheduler;
    if (scheduler == null) return;

    _lastSyncIssue = null;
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
      await _scheduleSingleDose(med, i, clearPreviousOnSuccess: false);
    }
    for (var i = currentCount; i < previousDoseCount; i++) {
      await scheduler.cancel(nativeAlarmIdForDose(med.id, i));
    }
  }

  Future<AlarmSyncIssue?> _scheduleSingleDose(
    Medication med,
    int doseIndex, {
    bool clearPreviousOnSuccess = true,
  }) async {
    final scheduler = _scheduler;
    if (scheduler == null) return null;
    final nativeId = nativeAlarmIdForDose(med.id, doseIndex);
    final nextAt = nextDailyOrWeeklyOccurrence(
      timeOfDayMinutes: med.scheduleMinutesOfDay[doseIndex],
      repeatDays: med.repeatDays,
      after: _clock.now(),
    );
    final message = med.notes.isNotEmpty
        ? '${med.dosage} · ${med.notes}'
        : med.dosage;
    try {
      await scheduler.schedule(
        AlarmRequest(
          id: nativeId,
          at: nextAt,
          title: med.name,
          message: message,
          kind: AlarmKind.medication,
        ),
      );
      if (clearPreviousOnSuccess) _lastSyncIssue = null;
      return null;
    } on AlarmRefused catch (e) {
      final issue = AlarmSyncIssue(
        nativeAlarmId: nativeId,
        reason: e.reason,
        itemId: med.id,
      );
      _lastSyncIssue = issue;
      _syncIssueCallback?.call(issue);
      return issue;
    }
  }
}
