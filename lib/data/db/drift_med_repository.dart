import 'package:drift/drift.dart';

import '../models/medication.dart';
import '../repositories/med_repository.dart';
import 'db_codecs.dart';
import 'wijit_database.dart';

/// Drift/SQLite implementation of [MedRepository].
class DriftMedRepository implements MedRepository {
  DriftMedRepository(this._db);

  final WijitDatabase _db;

  Medication _mapRow(MedRow row) => Medication(
    id: row.id,
    name: row.name,
    dosage: row.dosage,
    notes: row.notes,
    scheduleMinutesOfDay: decodeIntList(row.scheduleMinutesOfDay),
    repeatDays: decodeIntSet(row.repeatDays),
    enabled: row.enabled,
    lastTakenAt: decodeNullableDateTime(row.lastTakenAtMicros),
    createdAt: decodeDateTime(row.createdAtMicros),
    updatedAt: decodeDateTime(row.updatedAtMicros),
  );

  List<Medication> _sort(Iterable<Medication> items) {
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
  Future<List<Medication>> getAll() async {
    final rows = await _db.select(_db.meds).get();
    return _sort(rows.map(_mapRow));
  }

  @override
  Future<List<Medication>> getEnabled() async {
    final rows = await (_db.select(
      _db.meds,
    )..where((t) => t.enabled.equals(true))).get();
    return _sort(rows.map(_mapRow));
  }

  @override
  Future<Medication?> getById(int id) async {
    final row = await (_db.select(
      _db.meds,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<Medication> create(MedicationDraft draft) async {
    final id = await _db
        .into(_db.meds)
        .insert(
          MedsCompanion.insert(
            name: draft.name,
            dosage: draft.dosage,
            notes: Value(draft.notes),
            scheduleMinutesOfDay: encodeIntCollection(
              draft.scheduleMinutesOfDay,
            ),
            repeatDays: Value(encodeIntCollection(draft.repeatDays)),
            enabled: Value(draft.enabled),
            lastTakenAtMicros: Value(encodeNullableDateTime(draft.lastTakenAt)),
            createdAtMicros: encodeDateTime(draft.createdAt),
            updatedAtMicros: encodeDateTime(draft.updatedAt),
          ),
        );
    return Medication(
      id: id,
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
  }

  @override
  Future<void> update(Medication medication) async {
    final updated =
        await (_db.update(
          _db.meds,
        )..where((t) => t.id.equals(medication.id))).write(
          MedsCompanion(
            name: Value(medication.name),
            dosage: Value(medication.dosage),
            notes: Value(medication.notes),
            scheduleMinutesOfDay: Value(
              encodeIntCollection(medication.scheduleMinutesOfDay),
            ),
            repeatDays: Value(encodeIntCollection(medication.repeatDays)),
            enabled: Value(medication.enabled),
            lastTakenAtMicros: Value(
              encodeNullableDateTime(medication.lastTakenAt),
            ),
            createdAtMicros: Value(encodeDateTime(medication.createdAt)),
            updatedAtMicros: Value(encodeDateTime(medication.updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('Medication ${medication.id} does not exist');
    }
  }

  @override
  Future<void> setEnabled(
    int id,
    bool enabled, {
    required DateTime updatedAt,
  }) async {
    final updated = await (_db.update(_db.meds)..where((t) => t.id.equals(id)))
        .write(
          MedsCompanion(
            enabled: Value(enabled),
            updatedAtMicros: Value(encodeDateTime(updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('Medication $id does not exist');
    }
  }

  @override
  Future<void> markTaken(int id, DateTime takenAt) async {
    final micros = encodeDateTime(takenAt);
    final updated = await (_db.update(_db.meds)..where((t) => t.id.equals(id)))
        .write(
          MedsCompanion(
            lastTakenAtMicros: Value(micros),
            updatedAtMicros: Value(micros),
          ),
        );
    if (updated == 0) {
      throw StateError('Medication $id does not exist');
    }
  }

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_db.meds)..where((t) => t.id.equals(id))).go();
  }
}
