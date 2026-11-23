/// Categories of reminders handled by WIJIT. Pure Dart (constitution II).
enum ReminderKind {
  water,
  stretch,
  bedtime,
  screenTime,
  alarm,
  med,
  event,
  timer,
  custom,
}

/// Soft nudges are suppressed and queued while busy; hard reminders bypass the
/// game gate (docs/ARCHITECTURE.md).
enum ReminderPriority { soft, hard }

/// How a reminder determines its scheduled times.
enum ReminderScheduleType { interval, dailyTime, weeklyDays, oneOff }

/// Lifecycle status of a single scheduled reminder occurrence.
enum ReminderInstanceStatus {
  pending,
  shown,
  acted,
  snoozed,
  retracted,
  suppressed,
  dismissed,
}

const Object _sentinel = Object();

String _requireNonEmpty(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError.value(value, field, 'must not be empty');
  }
  return trimmed;
}

Set<int> _validateRepeatDays(Set<int> days, {required bool requireNonEmpty}) {
  if (requireNonEmpty && days.isEmpty) {
    throw ArgumentError.value(days, 'repeatDays', 'must not be empty');
  }
  for (final day in days) {
    if (day < 1 || day > 7) {
      throw ArgumentError.value(
        days,
        'repeatDays',
        'must contain ISO weekdays 1..7',
      );
    }
  }
  return Set<int>.unmodifiable(days);
}

void _validateSchedule({
  required ReminderScheduleType scheduleType,
  required int? intervalMinutes,
  required int? timeOfDayMinutes,
  required Set<int> repeatDays,
  required DateTime? scheduledAt,
}) {
  switch (scheduleType) {
    case ReminderScheduleType.interval:
      if (intervalMinutes == null || intervalMinutes <= 0) {
        throw ArgumentError.value(
          intervalMinutes,
          'intervalMinutes',
          'must be positive for interval schedules',
        );
      }
    case ReminderScheduleType.dailyTime:
      if (timeOfDayMinutes == null ||
          timeOfDayMinutes < 0 ||
          timeOfDayMinutes > 1439) {
        throw ArgumentError.value(
          timeOfDayMinutes,
          'timeOfDayMinutes',
          'must be in 0..1439 for dailyTime schedules',
        );
      }
    case ReminderScheduleType.weeklyDays:
      if (timeOfDayMinutes == null ||
          timeOfDayMinutes < 0 ||
          timeOfDayMinutes > 1439) {
        throw ArgumentError.value(
          timeOfDayMinutes,
          'timeOfDayMinutes',
          'must be in 0..1439 for weeklyDays schedules',
        );
      }
      _validateRepeatDays(repeatDays, requireNonEmpty: true);
    case ReminderScheduleType.oneOff:
      if (scheduledAt == null) {
        throw ArgumentError.value(
          scheduledAt,
          'scheduledAt',
          'is required for oneOff schedules',
        );
      }
  }
}

bool _setEquals<T>(Set<T> a, Set<T> b) =>
    a.length == b.length && a.containsAll(b);

/// Input used to create a new [Reminder].
class ReminderDraft {
  ReminderDraft({
    required String title,
    this.message = '',
    required this.kind,
    required this.priority,
    required this.scheduleType,
    this.intervalMinutes,
    this.timeOfDayMinutes,
    Set<int> repeatDays = const {},
    this.scheduledAt,
    this.enabled = true,
    this.sourceType,
    this.sourceId,
    required this.createdAt,
    DateTime? updatedAt,
  }) : title = _requireNonEmpty(title, 'title'),
       repeatDays = _validateRepeatDays(
         repeatDays,
         requireNonEmpty: scheduleType == ReminderScheduleType.weeklyDays,
       ),
       updatedAt = updatedAt ?? createdAt {
    _validateSchedule(
      scheduleType: scheduleType,
      intervalMinutes: intervalMinutes,
      timeOfDayMinutes: timeOfDayMinutes,
      repeatDays: this.repeatDays,
      scheduledAt: scheduledAt,
    );
    if (sourceId != null && sourceId! <= 0) {
      throw ArgumentError.value(sourceId, 'sourceId', 'must be positive');
    }
  }

  final String title;
  final String message;
  final ReminderKind kind;
  final ReminderPriority priority;
  final ReminderScheduleType scheduleType;
  final int? intervalMinutes;
  final int? timeOfDayMinutes;
  final Set<int> repeatDays;
  final DateTime? scheduledAt;
  final bool enabled;
  final String? sourceType;
  final int? sourceId;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Persisted reminder rule (maps to `reminders`).
class Reminder {
  Reminder({
    required this.id,
    required String title,
    this.message = '',
    required this.kind,
    required this.priority,
    required this.scheduleType,
    this.intervalMinutes,
    this.timeOfDayMinutes,
    Set<int> repeatDays = const {},
    this.scheduledAt,
    this.enabled = true,
    this.sourceType,
    this.sourceId,
    required this.createdAt,
    required this.updatedAt,
  }) : title = _requireNonEmpty(title, 'title'),
       repeatDays = _validateRepeatDays(
         repeatDays,
         requireNonEmpty: scheduleType == ReminderScheduleType.weeklyDays,
       ) {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'must be positive');
    }
    _validateSchedule(
      scheduleType: scheduleType,
      intervalMinutes: intervalMinutes,
      timeOfDayMinutes: timeOfDayMinutes,
      repeatDays: this.repeatDays,
      scheduledAt: scheduledAt,
    );
    if (sourceId != null && sourceId! <= 0) {
      throw ArgumentError.value(sourceId, 'sourceId', 'must be positive');
    }
  }

  final int id;
  final String title;
  final String message;
  final ReminderKind kind;
  final ReminderPriority priority;
  final ReminderScheduleType scheduleType;
  final int? intervalMinutes;
  final int? timeOfDayMinutes;
  final Set<int> repeatDays;
  final DateTime? scheduledAt;
  final bool enabled;
  final String? sourceType;
  final int? sourceId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Reminder copyWith({
    int? id,
    String? title,
    String? message,
    ReminderKind? kind,
    ReminderPriority? priority,
    ReminderScheduleType? scheduleType,
    Object? intervalMinutes = _sentinel,
    Object? timeOfDayMinutes = _sentinel,
    Set<int>? repeatDays,
    Object? scheduledAt = _sentinel,
    bool? enabled,
    Object? sourceType = _sentinel,
    Object? sourceId = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      kind: kind ?? this.kind,
      priority: priority ?? this.priority,
      scheduleType: scheduleType ?? this.scheduleType,
      intervalMinutes: identical(intervalMinutes, _sentinel)
          ? this.intervalMinutes
          : intervalMinutes as int?,
      timeOfDayMinutes: identical(timeOfDayMinutes, _sentinel)
          ? this.timeOfDayMinutes
          : timeOfDayMinutes as int?,
      repeatDays: repeatDays ?? this.repeatDays,
      scheduledAt: identical(scheduledAt, _sentinel)
          ? this.scheduledAt
          : scheduledAt as DateTime?,
      enabled: enabled ?? this.enabled,
      sourceType: identical(sourceType, _sentinel)
          ? this.sourceType
          : sourceType as String?,
      sourceId: identical(sourceId, _sentinel)
          ? this.sourceId
          : sourceId as int?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.id == id &&
      other.title == title &&
      other.message == message &&
      other.kind == kind &&
      other.priority == priority &&
      other.scheduleType == scheduleType &&
      other.intervalMinutes == intervalMinutes &&
      other.timeOfDayMinutes == timeOfDayMinutes &&
      _setEquals(other.repeatDays, repeatDays) &&
      other.scheduledAt == scheduledAt &&
      other.enabled == enabled &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    message,
    kind,
    priority,
    scheduleType,
    intervalMinutes,
    timeOfDayMinutes,
    Object.hashAllUnordered(repeatDays),
    scheduledAt,
    enabled,
    sourceType,
    sourceId,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'Reminder(id: $id, title: $title, kind: ${kind.name}, '
      'priority: ${priority.name}, enabled: $enabled)';
}

/// Input used to create a new [ReminderInstance].
class ReminderInstanceDraft {
  ReminderInstanceDraft({
    required this.reminderId,
    required this.scheduledFor,
    this.status = ReminderInstanceStatus.pending,
    this.snoozedUntil,
    this.actedAt,
    required this.updatedAt,
  }) {
    if (reminderId <= 0) {
      throw ArgumentError.value(reminderId, 'reminderId', 'must be positive');
    }
    if (status == ReminderInstanceStatus.snoozed && snoozedUntil == null) {
      throw ArgumentError.value(
        snoozedUntil,
        'snoozedUntil',
        'is required when status is snoozed',
      );
    }
  }

  final int reminderId;
  final DateTime scheduledFor;
  final ReminderInstanceStatus status;
  final DateTime? snoozedUntil;
  final DateTime? actedAt;
  final DateTime updatedAt;
}

/// Persisted reminder occurrence (maps to `reminder_instances`).
class ReminderInstance {
  ReminderInstance({
    required this.id,
    required this.reminderId,
    required this.scheduledFor,
    required this.status,
    this.snoozedUntil,
    this.actedAt,
    required this.updatedAt,
  }) {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'must be positive');
    }
    if (reminderId <= 0) {
      throw ArgumentError.value(reminderId, 'reminderId', 'must be positive');
    }
    if (status == ReminderInstanceStatus.snoozed && snoozedUntil == null) {
      throw ArgumentError.value(
        snoozedUntil,
        'snoozedUntil',
        'is required when status is snoozed',
      );
    }
  }

  final int id;
  final int reminderId;
  final DateTime scheduledFor;
  final ReminderInstanceStatus status;
  final DateTime? snoozedUntil;
  final DateTime? actedAt;
  final DateTime updatedAt;

  /// Effective timestamp at which this occurrence becomes due.
  DateTime get effectiveDueAt =>
      status == ReminderInstanceStatus.snoozed && snoozedUntil != null
      ? snoozedUntil!
      : scheduledFor;

  ReminderInstance copyWith({
    int? id,
    int? reminderId,
    DateTime? scheduledFor,
    ReminderInstanceStatus? status,
    Object? snoozedUntil = _sentinel,
    Object? actedAt = _sentinel,
    DateTime? updatedAt,
  }) {
    return ReminderInstance(
      id: id ?? this.id,
      reminderId: reminderId ?? this.reminderId,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      status: status ?? this.status,
      snoozedUntil: identical(snoozedUntil, _sentinel)
          ? this.snoozedUntil
          : snoozedUntil as DateTime?,
      actedAt: identical(actedAt, _sentinel)
          ? this.actedAt
          : actedAt as DateTime?,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderInstance &&
      other.id == id &&
      other.reminderId == reminderId &&
      other.scheduledFor == scheduledFor &&
      other.status == status &&
      other.snoozedUntil == snoozedUntil &&
      other.actedAt == actedAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    reminderId,
    scheduledFor,
    status,
    snoozedUntil,
    actedAt,
    updatedAt,
  );

  @override
  String toString() =>
      'ReminderInstance(id: $id, reminderId: $reminderId, '
      'status: ${status.name}, scheduledFor: $scheduledFor)';
}
