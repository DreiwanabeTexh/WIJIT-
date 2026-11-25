const Object _sentinel = Object();

String _requireNonEmpty(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError.value(value, field, 'must not be empty');
  }
  return trimmed;
}

List<int> _normalizeScheduleTimes(List<int> times) {
  if (times.isEmpty) {
    throw ArgumentError.value(
      times,
      'scheduleMinutesOfDay',
      'must not be empty',
    );
  }
  for (final m in times) {
    if (m < 0 || m > 1439) {
      throw ArgumentError.value(
        times,
        'scheduleMinutesOfDay',
        'each value must be in 0..1439',
      );
    }
  }
  final unique = times.toSet().toList()..sort();
  return List<int>.unmodifiable(unique);
}

Set<int> _validateRepeatDays(Set<int> days) {
  for (final d in days) {
    if (d < 1 || d > 7) {
      throw ArgumentError.value(
        days,
        'repeatDays',
        'must contain ISO weekdays 1..7',
      );
    }
  }
  return Set<int>.unmodifiable(days);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _setEquals<T>(Set<T> a, Set<T> b) =>
    a.length == b.length && a.containsAll(b);

/// Input used to create a new [Medication]. Pure Dart (constitution II).
class MedicationDraft {
  MedicationDraft({
    required String name,
    required String dosage,
    this.notes = '',
    required List<int> scheduleMinutesOfDay,
    Set<int> repeatDays = const {},
    this.enabled = true,
    this.lastTakenAt,
    required this.createdAt,
    DateTime? updatedAt,
  }) : name = _requireNonEmpty(name, 'name'),
       dosage = _requireNonEmpty(dosage, 'dosage'),
       scheduleMinutesOfDay = _normalizeScheduleTimes(scheduleMinutesOfDay),
       repeatDays = _validateRepeatDays(repeatDays),
       updatedAt = updatedAt ?? createdAt;

  final String name;
  final String dosage;
  final String notes;
  final List<int> scheduleMinutesOfDay;
  final Set<int> repeatDays;
  final bool enabled;
  final DateTime? lastTakenAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Persisted medication schedule (maps to `meds`). Pure Dart (constitution II).
class Medication {
  Medication({
    required this.id,
    required String name,
    required String dosage,
    this.notes = '',
    required List<int> scheduleMinutesOfDay,
    Set<int> repeatDays = const {},
    this.enabled = true,
    this.lastTakenAt,
    required this.createdAt,
    required this.updatedAt,
  }) : name = _requireNonEmpty(name, 'name'),
       dosage = _requireNonEmpty(dosage, 'dosage'),
       scheduleMinutesOfDay = _normalizeScheduleTimes(scheduleMinutesOfDay),
       repeatDays = _validateRepeatDays(repeatDays) {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'must be positive');
    }
  }

  final int id;
  final String name;
  final String dosage;
  final String notes;
  final List<int> scheduleMinutesOfDay;
  final Set<int> repeatDays;
  final bool enabled;
  final DateTime? lastTakenAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Medication copyWith({
    int? id,
    String? name,
    String? dosage,
    String? notes,
    List<int>? scheduleMinutesOfDay,
    Set<int>? repeatDays,
    bool? enabled,
    Object? lastTakenAt = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      notes: notes ?? this.notes,
      scheduleMinutesOfDay: scheduleMinutesOfDay ?? this.scheduleMinutesOfDay,
      repeatDays: repeatDays ?? this.repeatDays,
      enabled: enabled ?? this.enabled,
      lastTakenAt: identical(lastTakenAt, _sentinel)
          ? this.lastTakenAt
          : lastTakenAt as DateTime?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Medication &&
      other.id == id &&
      other.name == name &&
      other.dosage == dosage &&
      other.notes == notes &&
      _listEquals(other.scheduleMinutesOfDay, scheduleMinutesOfDay) &&
      _setEquals(other.repeatDays, repeatDays) &&
      other.enabled == enabled &&
      other.lastTakenAt == lastTakenAt &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dosage,
    notes,
    Object.hashAll(scheduleMinutesOfDay),
    Object.hashAllUnordered(repeatDays),
    enabled,
    lastTakenAt,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'Medication(id: $id, name: $name, dosage: $dosage, enabled: $enabled)';
}

/// Input used to log a specific medication dose as taken (schema v2, SDG 3).
class MedDoseLogDraft {
  MedDoseLogDraft({
    required this.medId,
    required this.doseIndex,
    required this.scheduledFor,
    required this.takenAt,
  }) {
    if (medId <= 0) {
      throw ArgumentError.value(medId, 'medId', 'must be positive');
    }
    if (doseIndex < 0) {
      throw ArgumentError.value(doseIndex, 'doseIndex', 'must be >= 0');
    }
  }

  final int medId;
  final int doseIndex;
  final DateTime scheduledFor;
  final DateTime takenAt;
}

/// Persisted medication dose completion log (maps to `med_dose_logs`).
class MedDoseLog {
  MedDoseLog({
    required this.id,
    required this.medId,
    required this.doseIndex,
    required this.scheduledFor,
    required this.takenAt,
  }) {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'must be positive');
    }
    if (medId <= 0) {
      throw ArgumentError.value(medId, 'medId', 'must be positive');
    }
    if (doseIndex < 0) {
      throw ArgumentError.value(doseIndex, 'doseIndex', 'must be >= 0');
    }
  }

  final int id;
  final int medId;
  final int doseIndex;
  final DateTime scheduledFor;
  final DateTime takenAt;

  @override
  bool operator ==(Object other) =>
      other is MedDoseLog &&
      other.id == id &&
      other.medId == medId &&
      other.doseIndex == doseIndex &&
      other.scheduledFor == scheduledFor &&
      other.takenAt == takenAt;

  @override
  int get hashCode => Object.hash(id, medId, doseIndex, scheduledFor, takenAt);

  @override
  String toString() =>
      'MedDoseLog(id: $id, medId: $medId, doseIndex: $doseIndex, '
      'scheduledFor: $scheduledFor)';
}
