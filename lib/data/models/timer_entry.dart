/// Lifecycle state of a countdown timer. Pure Dart (constitution II).
enum TimerStatus { idle, running, paused, completed }

const Object _sentinel = Object();

String _requireNonEmpty(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError.value(value, field, 'must not be empty');
  }
  return trimmed;
}

void _validateTimer({
  required int durationSeconds,
  required int remainingSeconds,
  required TimerStatus status,
  required DateTime? endsAt,
}) {
  if (durationSeconds <= 0) {
    throw ArgumentError.value(
      durationSeconds,
      'durationSeconds',
      'must be positive',
    );
  }
  if (remainingSeconds < 0 || remainingSeconds > durationSeconds) {
    throw ArgumentError.value(
      remainingSeconds,
      'remainingSeconds',
      'must be in 0..durationSeconds',
    );
  }
  if (status == TimerStatus.running && endsAt == null) {
    throw ArgumentError.value(
      endsAt,
      'endsAt',
      'is required when status is running',
    );
  }
}

/// Input used to create a new [TimerEntry].
class TimerEntryDraft {
  TimerEntryDraft({
    required String label,
    required this.durationSeconds,
    int? remainingSeconds,
    this.status = TimerStatus.idle,
    this.startedAt,
    this.endsAt,
    required this.createdAt,
    DateTime? updatedAt,
  }) : label = _requireNonEmpty(label, 'label'),
       remainingSeconds = remainingSeconds ?? durationSeconds,
       updatedAt = updatedAt ?? createdAt {
    _validateTimer(
      durationSeconds: durationSeconds,
      remainingSeconds: this.remainingSeconds,
      status: status,
      endsAt: endsAt,
    );
  }

  final String label;
  final int durationSeconds;
  final int remainingSeconds;
  final TimerStatus status;
  final DateTime? startedAt;
  final DateTime? endsAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Persisted countdown timer (maps to `timers`). Named `TimerEntry` to avoid
/// colliding with `dart:async`'s `Timer`.
class TimerEntry {
  TimerEntry({
    required this.id,
    required String label,
    required this.durationSeconds,
    required this.remainingSeconds,
    required this.status,
    this.startedAt,
    this.endsAt,
    required this.createdAt,
    required this.updatedAt,
  }) : label = _requireNonEmpty(label, 'label') {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'must be positive');
    }
    _validateTimer(
      durationSeconds: durationSeconds,
      remainingSeconds: remainingSeconds,
      status: status,
      endsAt: endsAt,
    );
  }

  final int id;
  final String label;
  final int durationSeconds;
  final int remainingSeconds;
  final TimerStatus status;
  final DateTime? startedAt;
  final DateTime? endsAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  TimerEntry copyWith({
    int? id,
    String? label,
    int? durationSeconds,
    int? remainingSeconds,
    TimerStatus? status,
    Object? startedAt = _sentinel,
    Object? endsAt = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TimerEntry(
      id: id ?? this.id,
      label: label ?? this.label,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      status: status ?? this.status,
      startedAt: identical(startedAt, _sentinel)
          ? this.startedAt
          : startedAt as DateTime?,
      endsAt: identical(endsAt, _sentinel) ? this.endsAt : endsAt as DateTime?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TimerEntry &&
      other.id == id &&
      other.label == label &&
      other.durationSeconds == durationSeconds &&
      other.remainingSeconds == remainingSeconds &&
      other.status == status &&
      other.startedAt == startedAt &&
      other.endsAt == endsAt &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    label,
    durationSeconds,
    remainingSeconds,
    status,
    startedAt,
    endsAt,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'TimerEntry(id: $id, label: $label, status: ${status.name}, '
      'remaining: ${remainingSeconds}s)';
}
