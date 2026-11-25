const Object _sentinel = Object();

String _requireNonEmpty(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError.value(value, field, 'must not be empty');
  }
  return trimmed;
}

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

DateTime _occurrenceInYear(DateTime base, int year) {
  final maxDay = _daysInMonth(year, base.month);
  final clampedDay = base.day > maxDay ? maxDay : base.day;
  return DateTime(
    year,
    base.month,
    clampedDay,
    base.hour,
    base.minute,
    base.second,
    base.millisecond,
    base.microsecond,
  );
}

/// Input used to create a new [ScheduleEvent]. Pure Dart (constitution II).
class ScheduleEventDraft {
  ScheduleEventDraft({
    required String title,
    this.description = '',
    required this.eventDate,
    this.isBirthday = false,
    bool? isAllDay,
    bool? recurYearly,
    this.remindBeforeMinutes = 60,
    this.enabled = true,
    this.acknowledgedOccurrence,
    required this.createdAt,
    DateTime? updatedAt,
  }) : title = _requireNonEmpty(title, 'title'),
       isAllDay = isAllDay ?? isBirthday,
       recurYearly = recurYearly ?? isBirthday,
       updatedAt = updatedAt ?? createdAt {
    if (remindBeforeMinutes < 0) {
      throw ArgumentError.value(
        remindBeforeMinutes,
        'remindBeforeMinutes',
        'must be >= 0',
      );
    }
  }

  final String title;
  final String description;
  final DateTime eventDate;
  final bool isBirthday;
  final bool isAllDay;
  final bool recurYearly;
  final int remindBeforeMinutes;
  final bool enabled;
  final DateTime? acknowledgedOccurrence;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Persisted user event or birthday (maps to `events`). Pure Dart (constitution II).
class ScheduleEvent {
  ScheduleEvent({
    required this.id,
    required String title,
    this.description = '',
    required this.eventDate,
    this.isBirthday = false,
    bool? isAllDay,
    bool? recurYearly,
    this.remindBeforeMinutes = 60,
    this.enabled = true,
    this.acknowledgedOccurrence,
    required this.createdAt,
    required this.updatedAt,
  }) : title = _requireNonEmpty(title, 'title'),
       isAllDay = isAllDay ?? isBirthday,
       recurYearly = recurYearly ?? isBirthday {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'must be positive');
    }
    if (remindBeforeMinutes < 0) {
      throw ArgumentError.value(
        remindBeforeMinutes,
        'remindBeforeMinutes',
        'must be >= 0',
      );
    }
  }

  final int id;
  final String title;
  final String description;
  final DateTime eventDate;
  final bool isBirthday;
  final bool isAllDay;
  final bool recurYearly;
  final int remindBeforeMinutes;
  final bool enabled;
  final DateTime? acknowledgedOccurrence;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Next occurrence of this event on or after [from].
  ///
  /// For yearly recurring events (such as birthdays), February 29 maps to
  /// February 28 in non-leap years.
  DateTime? nextOccurrenceOnOrAfter(DateTime from) {
    if (!recurYearly) {
      return eventDate.isBefore(from) ? null : eventDate;
    }
    final thisYear = _occurrenceInYear(eventDate, from.year);
    if (!thisYear.isBefore(from)) {
      return thisYear;
    }
    return _occurrenceInYear(eventDate, from.year + 1);
  }

  /// True when an enabled, unacknowledged occurrence's reminder window
  /// `[occurrence - remindBeforeMinutes, occurrence]` contains [now].
  bool isDueAt(DateTime now) {
    if (!enabled) return false;
    final occ = nextOccurrenceOnOrAfter(now);
    if (occ == null) return false;
    if (acknowledgedOccurrence != null && acknowledgedOccurrence == occ) {
      return false;
    }
    final triggerAt = occ.subtract(Duration(minutes: remindBeforeMinutes));
    return !triggerAt.isAfter(now) && !occ.isBefore(now);
  }

  ScheduleEvent copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? eventDate,
    bool? isBirthday,
    bool? isAllDay,
    bool? recurYearly,
    int? remindBeforeMinutes,
    bool? enabled,
    Object? acknowledgedOccurrence = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScheduleEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      eventDate: eventDate ?? this.eventDate,
      isBirthday: isBirthday ?? this.isBirthday,
      isAllDay: isAllDay ?? this.isAllDay,
      recurYearly: recurYearly ?? this.recurYearly,
      remindBeforeMinutes: remindBeforeMinutes ?? this.remindBeforeMinutes,
      enabled: enabled ?? this.enabled,
      acknowledgedOccurrence: identical(acknowledgedOccurrence, _sentinel)
          ? this.acknowledgedOccurrence
          : acknowledgedOccurrence as DateTime?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ScheduleEvent &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.eventDate == eventDate &&
      other.isBirthday == isBirthday &&
      other.isAllDay == isAllDay &&
      other.recurYearly == recurYearly &&
      other.remindBeforeMinutes == remindBeforeMinutes &&
      other.enabled == enabled &&
      other.acknowledgedOccurrence == acknowledgedOccurrence &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    eventDate,
    isBirthday,
    isAllDay,
    recurYearly,
    remindBeforeMinutes,
    enabled,
    acknowledgedOccurrence,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'ScheduleEvent(id: $id, title: $title, isBirthday: $isBirthday, '
      'eventDate: $eventDate)';
}
