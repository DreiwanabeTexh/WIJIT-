import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_med_repository.dart';
import '../../data/models/medication.dart';
import '../../data/repositories/med_repository.dart';
import '../../domain/clock.dart';

/// Screen contract for Medications (Spec 008).
abstract class MedsViewModel extends ChangeNotifier {
  List<Medication> get medications;
  List<Medication> get enabledMedications;
  bool get isLoading;
  String? get errorMessage;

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
  Future<void> deleteMedication(int medId);
}

/// Real repository-backed [MedsViewModel] (Checkpoint 3).
class RepositoryMedsViewModel extends MedsViewModel {
  RepositoryMedsViewModel(
    this._repo, {
    Clock? clock,
    List<Medication> initialMedications = const [],
  }) : _clock = clock ?? const SystemClock(),
       _medications = List<Medication>.unmodifiable(_sort(initialMedications));

  final MedRepository _repo;
  final Clock _clock;
  List<Medication> _medications;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  List<Medication> get medications => _medications;

  @override
  List<Medication> get enabledMedications =>
      List<Medication>.unmodifiable(_medications.where((m) => m.enabled));

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _medications = await _repo.getAll();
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
      final created = await _repo.create(
        MedicationDraft(
          name: name,
          dosage: dosage,
          notes: notes,
          scheduleMinutesOfDay: scheduleMinutesOfDay,
          repeatDays: repeatDays,
          createdAt: _clock.now(),
        ),
      );
      _medications = await _repo.getAll();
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
    await _repo.update(medication);
    _medications = await _repo.getAll();
    notifyListeners();
  }

  @override
  Future<void> toggleMedication(int medId, bool enabled) async {
    _errorMessage = null;
    await _repo.setEnabled(medId, enabled, updatedAt: _clock.now());
    _medications = await _repo.getAll();
    notifyListeners();
  }

  @override
  Future<void> markTaken(int medId) async {
    _errorMessage = null;
    await _repo.markTaken(medId, _clock.now());
    _medications = await _repo.getAll();
    notifyListeners();
  }

  @override
  Future<void> deleteMedication(int medId) async {
    _errorMessage = null;
    await _repo.delete(medId);
    _medications = await _repo.getAll();
    notifyListeners();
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
