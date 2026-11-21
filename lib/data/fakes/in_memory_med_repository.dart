import '../models/medication.dart';
import '../repositories/med_repository.dart';

/// Pure-Dart in-memory fake for [MedRepository].
class InMemoryMedRepository implements MedRepository {
  InMemoryMedRepository({Iterable<Medication> initialMeds = const []}) {
    for (final med in initialMeds) {
      _meds[med.id] = med;
      if (med.id >= _nextId) _nextId = med.id + 1;
    }
  }

  final Map<int, Medication> _meds = {};
  int _nextId = 1;

  List<Medication> _sorted(Iterable<Medication> items) {
    final list = items.toList()
      ..sort((a, b) {
        final timeCmp = a.scheduleMinutesOfDay.first.compareTo(
          b.scheduleMinutesOfDay.first,
        );
        if (timeCmp != 0) return timeCmp;
        final nameCmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return nameCmp != 0 ? nameCmp : a.id.compareTo(b.id);
      });
    return List.unmodifiable(list);
  }

  @override
  Future<List<Medication>> getAll() async => _sorted(_meds.values);

  @override
  Future<List<Medication>> getEnabled() async =>
      _sorted(_meds.values.where((m) => m.enabled));

  @override
  Future<Medication?> getById(int id) async => _meds[id];

  @override
  Future<Medication> create(MedicationDraft draft) async {
    final med = Medication(
      id: _nextId++,
      name: draft.name,
      dosage: draft.dosage,
      notes: draft.notes,
      scheduleMinutesOfDay: draft.scheduleMinutesOfDay,
      repeatDays: draft.repeatDays,
      enabled: draft.enabled,
      lastTakenAt: draft.lastTakenAt,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );
    _meds[med.id] = med;
    return med;
  }

  @override
  Future<void> update(Medication medication) async {
    if (!_meds.containsKey(medication.id)) {
      throw StateError('Medication ${medication.id} does not exist');
    }
    _meds[medication.id] = medication;
  }

  @override
  Future<void> setEnabled(
    int id,
    bool enabled, {
    required DateTime updatedAt,
  }) async {
    final existing = _meds[id];
    if (existing == null) {
      throw StateError('Medication $id does not exist');
    }
    _meds[id] = existing.copyWith(enabled: enabled, updatedAt: updatedAt);
  }

  @override
  Future<void> markTaken(int id, DateTime takenAt) async {
    final existing = _meds[id];
    if (existing == null) {
      throw StateError('Medication $id does not exist');
    }
    _meds[id] = existing.copyWith(lastTakenAt: takenAt, updatedAt: takenAt);
  }

  @override
  Future<void> delete(int id) async {
    _meds.remove(id);
  }
}
