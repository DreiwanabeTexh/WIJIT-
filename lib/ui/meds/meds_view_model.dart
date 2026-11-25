import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_med_repository.dart';
import '../../data/features/med_feature.dart';
import '../../data/models/medication.dart';
import '../../data/repositories/med_repository.dart';
import '../../domain/clock.dart';
import '../../platform/alarm_scheduler.dart';

/// Screen contract for Medications (Spec 008).
abstract class MedsViewModel extends ChangeNotifier {
  List<Medication> get medications;
  List<Medication> get enabledMedications;
  DailyMedAdherence get todayAdherence;
  bool get isLoading;
  String? get errorMessage;
  String? get syncWarning;

  Set<int> takenDoseIndicesToday(int medId) =>
      todayAdherence.takenIndicesFor(medId);
  DateTime? nextDoseAt(Medication medication);

  Future<void> refresh();
  Future<Medication> addMedication({
    required String name,
    required String dosage,
    required List<int> scheduleMinutesOfDay,
    Set<int> repeatDays = const {},
    String notes = '',
  });
  Future<void> editMedication(Medication medication);
  Future<void> toggleMedication(int medId, bool enabled);
  Future<void> markTaken(int medId);
  Future<void> markDoseTaken(int medId, int doseIndex);
  Future<void> deleteMedication(int medId);
  void clearError();
  void clearSyncWarning();
}

/// Real repository-backed [MedsViewModel] (Checkpoints 3 & 4).
///
/// When [alarmScheduler] (Spec 012) is provided, every create, edit, toggle,
/// and delete automatically keeps native medication exact alarms in sync.
class RepositoryMedsViewModel extends MedsViewModel {
  RepositoryMedsViewModel(
    MedRepository repo, {
    Clock? clock,
    AlarmScheduler? alarmScheduler,
    List<Medication> initialMedications = const [],
  }) : _feature = MedFeature(
         repo,
         clock ?? const SystemClock(),
         alarmScheduler: alarmScheduler,
       ),
       _medications = List<Medication>.unmodifiable(_sort(initialMedications)),
       _todayAdherence = _initialAdherence(
         initialMedications,
         (clock ?? const SystemClock()).now(),
       );

  final MedFeature _feature;
  List<Medication> _medications;
  DailyMedAdherence _todayAdherence;
  bool _isLoading = false;
  String? _errorMessage;
  String? _syncWarning;

  @override
  List<Medication> get medications => _medications;

  @override
  List<Medication> get enabledMedications =>
      List<Medication>.unmodifiable(_medications.where((m) => m.enabled));

  @override
  DailyMedAdherence get todayAdherence => _todayAdherence;

  @override
  DateTime? nextDoseAt(Medication medication) =>
      _feature.nextDoseAt(medication);

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  String? get syncWarning => _syncWarning;

  Future<void> _syncState() async {
    _medications = await _feature.listAll();
    _todayAdherence = await _feature.getDailyAdherence();
  }

  void _captureSyncWarning() {
    _syncWarning = _feature.lastSyncIssue?.userMessage;
  }

  @override
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void clearSyncWarning() {
    _feature.clearLastSyncIssue();
    if (_syncWarning == null) return;
    _syncWarning = null;
    notifyListeners();
  }

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _syncState();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  Future<Medication> addMedication({
    required String name,
    required String dosage,
    required List<int> scheduleMinutesOfDay,
    Set<int> repeatDays = const {},
    String notes = '',
  }) async {
    _errorMessage = null;
    try {
      final created = await _feature.create(
        name: name,
        dosage: dosage,
        notes: notes,
        scheduleMinutesOfDay: scheduleMinutesOfDay,
        repeatDays: repeatDays,
      );
      _captureSyncWarning();
      await _syncState();
      notifyListeners();
      return created;
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid medication';
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> editMedication(Medication medication) async {
    _errorMessage = null;
    await _feature.edit(medication);
    _captureSyncWarning();
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> toggleMedication(int medId, bool enabled) async {
    _errorMessage = null;
    await _feature.setEnabled(medId, enabled);
    _captureSyncWarning();
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> markTaken(int medId) async {
    _errorMessage = null;
    await _feature.markTaken(medId);
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> markDoseTaken(int medId, int doseIndex) async {
    _errorMessage = null;
    await _feature.markDoseTaken(medId, doseIndex);
    await _syncState();
    notifyListeners();
  }

  @override
  Future<void> deleteMedication(int medId) async {
    _errorMessage = null;
    await _feature.delete(medId);
    _captureSyncWarning();
    await _syncState();
    notifyListeners();
  }

  static DailyMedAdherence _initialAdherence(
    Iterable<Medication> meds,
    DateTime now,
  ) {
    var scheduled = 0;
    for (final med in meds) {
      if (!med.enabled) continue;
      if (med.repeatDays.isEmpty || med.repeatDays.contains(now.weekday)) {
        scheduled += med.scheduleMinutesOfDay.length;
      }
    }
    return DailyMedAdherence(
      date: now,
      scheduledDoses: scheduled,
      takenDoseIndicesByMedId: const {},
    );
  }

  static List<Medication> _sort(Iterable<Medication> items) {
    final list = items.toList()
      ..sort((a, b) {
        final cmp = a.scheduleMinutesOfDay.first.compareTo(
          b.scheduleMinutesOfDay.first,
        );
        if (cmp != 0) return cmp;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return list;
  }
}

/// Checkpoint 1 fake implementation for Assets 1's Meds screen.
class FakeMedsViewModel extends RepositoryMedsViewModel {
  factory FakeMedsViewModel({
    Clock? clock,
    bool seeded = true,
    List<Medication>? initialMedications,
  }) {
    final activeClock = clock ?? const SystemClock();
    final seed =
        initialMedications ??
        (seeded ? _defaultMedications(activeClock.now()) : const []);
    return FakeMedsViewModel._(
      InMemoryMedRepository(initialMeds: seed),
      clock: activeClock,
      initialMedications: seed,
    );
  }

  FakeMedsViewModel._(super.repo, {super.clock, super.initialMedications});

  static List<Medication> _defaultMedications(DateTime now) => [
    Medication(
      id: 1,
      name: 'Vitamin C',
      dosage: '500 mg',
      notes: 'Take after breakfast',
      scheduleMinutesOfDay: const [8 * 60],
      createdAt: now,
      updatedAt: now,
    ),
    Medication(
      id: 2,
      name: 'Multivitamin',
      dosage: '1 tablet',
      notes: 'With dinner',
      scheduleMinutesOfDay: const [20 * 60],
      createdAt: now,
      updatedAt: now,
    ),
  ];
}
