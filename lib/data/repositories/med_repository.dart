import '../models/medication.dart';

/// Local storage contract for `meds`. Pure Dart (constitution II).
abstract class MedRepository {
  /// All medications ordered by earliest daily time, then name, then ID.
  Future<List<Medication>> getAll();

  Future<List<Medication>> getEnabled();
  Future<Medication?> getById(int id);
  Future<Medication> create(MedicationDraft draft);
  Future<void> update(Medication medication);
  Future<void> setEnabled(int id, bool enabled, {required DateTime updatedAt});
  Future<void> markTaken(int id, DateTime takenAt);
  Future<void> delete(int id);
}
