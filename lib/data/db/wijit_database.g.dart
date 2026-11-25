// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wijit_database.dart';

// ignore_for_file: type=lint
class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleTypeMeta = const VerificationMeta(
    'scheduleType',
  );
  @override
  late final GeneratedColumn<String> scheduleType = GeneratedColumn<String>(
    'schedule_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalMinutesMeta = const VerificationMeta(
    'intervalMinutes',
  );
  @override
  late final GeneratedColumn<int> intervalMinutes = GeneratedColumn<int>(
    'interval_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeOfDayMinutesMeta = const VerificationMeta(
    'timeOfDayMinutes',
  );
  @override
  late final GeneratedColumn<int> timeOfDayMinutes = GeneratedColumn<int>(
    'time_of_day_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatDaysMeta = const VerificationMeta(
    'repeatDays',
  );
  @override
  late final GeneratedColumn<String> repeatDays = GeneratedColumn<String>(
    'repeat_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _scheduledAtMicrosMeta = const VerificationMeta(
    'scheduledAtMicros',
  );
  @override
  late final GeneratedColumn<int> scheduledAtMicros = GeneratedColumn<int>(
    'scheduled_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    message,
    kind,
    priority,
    scheduleType,
    intervalMinutes,
    timeOfDayMinutes,
    repeatDays,
    scheduledAtMicros,
    enabled,
    sourceType,
    sourceId,
    createdAtMicros,
    updatedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('schedule_type')) {
      context.handle(
        _scheduleTypeMeta,
        scheduleType.isAcceptableOrUnknown(
          data['schedule_type']!,
          _scheduleTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleTypeMeta);
    }
    if (data.containsKey('interval_minutes')) {
      context.handle(
        _intervalMinutesMeta,
        intervalMinutes.isAcceptableOrUnknown(
          data['interval_minutes']!,
          _intervalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('time_of_day_minutes')) {
      context.handle(
        _timeOfDayMinutesMeta,
        timeOfDayMinutes.isAcceptableOrUnknown(
          data['time_of_day_minutes']!,
          _timeOfDayMinutesMeta,
        ),
      );
    }
    if (data.containsKey('repeat_days')) {
      context.handle(
        _repeatDaysMeta,
        repeatDays.isAcceptableOrUnknown(data['repeat_days']!, _repeatDaysMeta),
      );
    }
    if (data.containsKey('scheduled_at_micros')) {
      context.handle(
        _scheduledAtMicrosMeta,
        scheduledAtMicros.isAcceptableOrUnknown(
          data['scheduled_at_micros']!,
          _scheduledAtMicrosMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      scheduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_type'],
      )!,
      intervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_minutes'],
      ),
      timeOfDayMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_of_day_minutes'],
      ),
      repeatDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_days'],
      )!,
      scheduledAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_at_micros'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  final int id;
  final String title;
  final String message;
  final String kind;
  final String priority;
  final String scheduleType;
  final int? intervalMinutes;
  final int? timeOfDayMinutes;
  final String repeatDays;
  final int? scheduledAtMicros;
  final bool enabled;
  final String? sourceType;
  final int? sourceId;
  final int createdAtMicros;
  final int updatedAtMicros;
  const ReminderRow({
    required this.id,
    required this.title,
    required this.message,
    required this.kind,
    required this.priority,
    required this.scheduleType,
    this.intervalMinutes,
    this.timeOfDayMinutes,
    required this.repeatDays,
    this.scheduledAtMicros,
    required this.enabled,
    this.sourceType,
    this.sourceId,
    required this.createdAtMicros,
    required this.updatedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['message'] = Variable<String>(message);
    map['kind'] = Variable<String>(kind);
    map['priority'] = Variable<String>(priority);
    map['schedule_type'] = Variable<String>(scheduleType);
    if (!nullToAbsent || intervalMinutes != null) {
      map['interval_minutes'] = Variable<int>(intervalMinutes);
    }
    if (!nullToAbsent || timeOfDayMinutes != null) {
      map['time_of_day_minutes'] = Variable<int>(timeOfDayMinutes);
    }
    map['repeat_days'] = Variable<String>(repeatDays);
    if (!nullToAbsent || scheduledAtMicros != null) {
      map['scheduled_at_micros'] = Variable<int>(scheduledAtMicros);
    }
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || sourceType != null) {
      map['source_type'] = Variable<String>(sourceType);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<int>(sourceId);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      title: Value(title),
      message: Value(message),
      kind: Value(kind),
      priority: Value(priority),
      scheduleType: Value(scheduleType),
      intervalMinutes: intervalMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalMinutes),
      timeOfDayMinutes: timeOfDayMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(timeOfDayMinutes),
      repeatDays: Value(repeatDays),
      scheduledAtMicros: scheduledAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledAtMicros),
      enabled: Value(enabled),
      sourceType: sourceType == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceType),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      message: serializer.fromJson<String>(json['message']),
      kind: serializer.fromJson<String>(json['kind']),
      priority: serializer.fromJson<String>(json['priority']),
      scheduleType: serializer.fromJson<String>(json['scheduleType']),
      intervalMinutes: serializer.fromJson<int?>(json['intervalMinutes']),
      timeOfDayMinutes: serializer.fromJson<int?>(json['timeOfDayMinutes']),
      repeatDays: serializer.fromJson<String>(json['repeatDays']),
      scheduledAtMicros: serializer.fromJson<int?>(json['scheduledAtMicros']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      sourceType: serializer.fromJson<String?>(json['sourceType']),
      sourceId: serializer.fromJson<int?>(json['sourceId']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'message': serializer.toJson<String>(message),
      'kind': serializer.toJson<String>(kind),
      'priority': serializer.toJson<String>(priority),
      'scheduleType': serializer.toJson<String>(scheduleType),
      'intervalMinutes': serializer.toJson<int?>(intervalMinutes),
      'timeOfDayMinutes': serializer.toJson<int?>(timeOfDayMinutes),
      'repeatDays': serializer.toJson<String>(repeatDays),
      'scheduledAtMicros': serializer.toJson<int?>(scheduledAtMicros),
      'enabled': serializer.toJson<bool>(enabled),
      'sourceType': serializer.toJson<String?>(sourceType),
      'sourceId': serializer.toJson<int?>(sourceId),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
    };
  }

  ReminderRow copyWith({
    int? id,
    String? title,
    String? message,
    String? kind,
    String? priority,
    String? scheduleType,
    Value<int?> intervalMinutes = const Value.absent(),
    Value<int?> timeOfDayMinutes = const Value.absent(),
    String? repeatDays,
    Value<int?> scheduledAtMicros = const Value.absent(),
    bool? enabled,
    Value<String?> sourceType = const Value.absent(),
    Value<int?> sourceId = const Value.absent(),
    int? createdAtMicros,
    int? updatedAtMicros,
  }) => ReminderRow(
    id: id ?? this.id,
    title: title ?? this.title,
    message: message ?? this.message,
    kind: kind ?? this.kind,
    priority: priority ?? this.priority,
    scheduleType: scheduleType ?? this.scheduleType,
    intervalMinutes: intervalMinutes.present
        ? intervalMinutes.value
        : this.intervalMinutes,
    timeOfDayMinutes: timeOfDayMinutes.present
        ? timeOfDayMinutes.value
        : this.timeOfDayMinutes,
    repeatDays: repeatDays ?? this.repeatDays,
    scheduledAtMicros: scheduledAtMicros.present
        ? scheduledAtMicros.value
        : this.scheduledAtMicros,
    enabled: enabled ?? this.enabled,
    sourceType: sourceType.present ? sourceType.value : this.sourceType,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      message: data.message.present ? data.message.value : this.message,
      kind: data.kind.present ? data.kind.value : this.kind,
      priority: data.priority.present ? data.priority.value : this.priority,
      scheduleType: data.scheduleType.present
          ? data.scheduleType.value
          : this.scheduleType,
      intervalMinutes: data.intervalMinutes.present
          ? data.intervalMinutes.value
          : this.intervalMinutes,
      timeOfDayMinutes: data.timeOfDayMinutes.present
          ? data.timeOfDayMinutes.value
          : this.timeOfDayMinutes,
      repeatDays: data.repeatDays.present
          ? data.repeatDays.value
          : this.repeatDays,
      scheduledAtMicros: data.scheduledAtMicros.present
          ? data.scheduledAtMicros.value
          : this.scheduledAtMicros,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('kind: $kind, ')
          ..write('priority: $priority, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('timeOfDayMinutes: $timeOfDayMinutes, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('scheduledAtMicros: $scheduledAtMicros, ')
          ..write('enabled: $enabled, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }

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
    repeatDays,
    scheduledAtMicros,
    enabled,
    sourceType,
    sourceId,
    createdAtMicros,
    updatedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.message == this.message &&
          other.kind == this.kind &&
          other.priority == this.priority &&
          other.scheduleType == this.scheduleType &&
          other.intervalMinutes == this.intervalMinutes &&
          other.timeOfDayMinutes == this.timeOfDayMinutes &&
          other.repeatDays == this.repeatDays &&
          other.scheduledAtMicros == this.scheduledAtMicros &&
          other.enabled == this.enabled &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> message;
  final Value<String> kind;
  final Value<String> priority;
  final Value<String> scheduleType;
  final Value<int?> intervalMinutes;
  final Value<int?> timeOfDayMinutes;
  final Value<String> repeatDays;
  final Value<int?> scheduledAtMicros;
  final Value<bool> enabled;
  final Value<String?> sourceType;
  final Value<int?> sourceId;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.message = const Value.absent(),
    this.kind = const Value.absent(),
    this.priority = const Value.absent(),
    this.scheduleType = const Value.absent(),
    this.intervalMinutes = const Value.absent(),
    this.timeOfDayMinutes = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.scheduledAtMicros = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
  });
  RemindersCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.message = const Value.absent(),
    required String kind,
    required String priority,
    required String scheduleType,
    this.intervalMinutes = const Value.absent(),
    this.timeOfDayMinutes = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.scheduledAtMicros = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    required int createdAtMicros,
    required int updatedAtMicros,
  }) : title = Value(title),
       kind = Value(kind),
       priority = Value(priority),
       scheduleType = Value(scheduleType),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<ReminderRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? message,
    Expression<String>? kind,
    Expression<String>? priority,
    Expression<String>? scheduleType,
    Expression<int>? intervalMinutes,
    Expression<int>? timeOfDayMinutes,
    Expression<String>? repeatDays,
    Expression<int>? scheduledAtMicros,
    Expression<bool>? enabled,
    Expression<String>? sourceType,
    Expression<int>? sourceId,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (kind != null) 'kind': kind,
      if (priority != null) 'priority': priority,
      if (scheduleType != null) 'schedule_type': scheduleType,
      if (intervalMinutes != null) 'interval_minutes': intervalMinutes,
      if (timeOfDayMinutes != null) 'time_of_day_minutes': timeOfDayMinutes,
      if (repeatDays != null) 'repeat_days': repeatDays,
      if (scheduledAtMicros != null) 'scheduled_at_micros': scheduledAtMicros,
      if (enabled != null) 'enabled': enabled,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? message,
    Value<String>? kind,
    Value<String>? priority,
    Value<String>? scheduleType,
    Value<int?>? intervalMinutes,
    Value<int?>? timeOfDayMinutes,
    Value<String>? repeatDays,
    Value<int?>? scheduledAtMicros,
    Value<bool>? enabled,
    Value<String?>? sourceType,
    Value<int?>? sourceId,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      kind: kind ?? this.kind,
      priority: priority ?? this.priority,
      scheduleType: scheduleType ?? this.scheduleType,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      timeOfDayMinutes: timeOfDayMinutes ?? this.timeOfDayMinutes,
      repeatDays: repeatDays ?? this.repeatDays,
      scheduledAtMicros: scheduledAtMicros ?? this.scheduledAtMicros,
      enabled: enabled ?? this.enabled,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (scheduleType.present) {
      map['schedule_type'] = Variable<String>(scheduleType.value);
    }
    if (intervalMinutes.present) {
      map['interval_minutes'] = Variable<int>(intervalMinutes.value);
    }
    if (timeOfDayMinutes.present) {
      map['time_of_day_minutes'] = Variable<int>(timeOfDayMinutes.value);
    }
    if (repeatDays.present) {
      map['repeat_days'] = Variable<String>(repeatDays.value);
    }
    if (scheduledAtMicros.present) {
      map['scheduled_at_micros'] = Variable<int>(scheduledAtMicros.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('kind: $kind, ')
          ..write('priority: $priority, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('timeOfDayMinutes: $timeOfDayMinutes, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('scheduledAtMicros: $scheduledAtMicros, ')
          ..write('enabled: $enabled, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }
}

class $ReminderInstancesTable extends ReminderInstances
    with TableInfo<$ReminderInstancesTable, ReminderInstanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderInstancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _reminderIdMeta = const VerificationMeta(
    'reminderId',
  );
  @override
  late final GeneratedColumn<int> reminderId = GeneratedColumn<int>(
    'reminder_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reminders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _scheduledForMicrosMeta =
      const VerificationMeta('scheduledForMicros');
  @override
  late final GeneratedColumn<int> scheduledForMicros = GeneratedColumn<int>(
    'scheduled_for_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snoozedUntilMicrosMeta =
      const VerificationMeta('snoozedUntilMicros');
  @override
  late final GeneratedColumn<int> snoozedUntilMicros = GeneratedColumn<int>(
    'snoozed_until_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actedAtMicrosMeta = const VerificationMeta(
    'actedAtMicros',
  );
  @override
  late final GeneratedColumn<int> actedAtMicros = GeneratedColumn<int>(
    'acted_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reminderId,
    scheduledForMicros,
    status,
    snoozedUntilMicros,
    actedAtMicros,
    updatedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_instances';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderInstanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reminder_id')) {
      context.handle(
        _reminderIdMeta,
        reminderId.isAcceptableOrUnknown(data['reminder_id']!, _reminderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderIdMeta);
    }
    if (data.containsKey('scheduled_for_micros')) {
      context.handle(
        _scheduledForMicrosMeta,
        scheduledForMicros.isAcceptableOrUnknown(
          data['scheduled_for_micros']!,
          _scheduledForMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledForMicrosMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('snoozed_until_micros')) {
      context.handle(
        _snoozedUntilMicrosMeta,
        snoozedUntilMicros.isAcceptableOrUnknown(
          data['snoozed_until_micros']!,
          _snoozedUntilMicrosMeta,
        ),
      );
    }
    if (data.containsKey('acted_at_micros')) {
      context.handle(
        _actedAtMicrosMeta,
        actedAtMicros.isAcceptableOrUnknown(
          data['acted_at_micros']!,
          _actedAtMicrosMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderInstanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderInstanceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      reminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_id'],
      )!,
      scheduledForMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_for_micros'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      snoozedUntilMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snoozed_until_micros'],
      ),
      actedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acted_at_micros'],
      ),
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
    );
  }

  @override
  $ReminderInstancesTable createAlias(String alias) {
    return $ReminderInstancesTable(attachedDatabase, alias);
  }
}

class ReminderInstanceRow extends DataClass
    implements Insertable<ReminderInstanceRow> {
  final int id;
  final int reminderId;
  final int scheduledForMicros;
  final String status;
  final int? snoozedUntilMicros;
  final int? actedAtMicros;
  final int updatedAtMicros;
  const ReminderInstanceRow({
    required this.id,
    required this.reminderId,
    required this.scheduledForMicros,
    required this.status,
    this.snoozedUntilMicros,
    this.actedAtMicros,
    required this.updatedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reminder_id'] = Variable<int>(reminderId);
    map['scheduled_for_micros'] = Variable<int>(scheduledForMicros);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || snoozedUntilMicros != null) {
      map['snoozed_until_micros'] = Variable<int>(snoozedUntilMicros);
    }
    if (!nullToAbsent || actedAtMicros != null) {
      map['acted_at_micros'] = Variable<int>(actedAtMicros);
    }
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    return map;
  }

  ReminderInstancesCompanion toCompanion(bool nullToAbsent) {
    return ReminderInstancesCompanion(
      id: Value(id),
      reminderId: Value(reminderId),
      scheduledForMicros: Value(scheduledForMicros),
      status: Value(status),
      snoozedUntilMicros: snoozedUntilMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntilMicros),
      actedAtMicros: actedAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(actedAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
    );
  }

  factory ReminderInstanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderInstanceRow(
      id: serializer.fromJson<int>(json['id']),
      reminderId: serializer.fromJson<int>(json['reminderId']),
      scheduledForMicros: serializer.fromJson<int>(json['scheduledForMicros']),
      status: serializer.fromJson<String>(json['status']),
      snoozedUntilMicros: serializer.fromJson<int?>(json['snoozedUntilMicros']),
      actedAtMicros: serializer.fromJson<int?>(json['actedAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reminderId': serializer.toJson<int>(reminderId),
      'scheduledForMicros': serializer.toJson<int>(scheduledForMicros),
      'status': serializer.toJson<String>(status),
      'snoozedUntilMicros': serializer.toJson<int?>(snoozedUntilMicros),
      'actedAtMicros': serializer.toJson<int?>(actedAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
    };
  }

  ReminderInstanceRow copyWith({
    int? id,
    int? reminderId,
    int? scheduledForMicros,
    String? status,
    Value<int?> snoozedUntilMicros = const Value.absent(),
    Value<int?> actedAtMicros = const Value.absent(),
    int? updatedAtMicros,
  }) => ReminderInstanceRow(
    id: id ?? this.id,
    reminderId: reminderId ?? this.reminderId,
    scheduledForMicros: scheduledForMicros ?? this.scheduledForMicros,
    status: status ?? this.status,
    snoozedUntilMicros: snoozedUntilMicros.present
        ? snoozedUntilMicros.value
        : this.snoozedUntilMicros,
    actedAtMicros: actedAtMicros.present
        ? actedAtMicros.value
        : this.actedAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
  );
  ReminderInstanceRow copyWithCompanion(ReminderInstancesCompanion data) {
    return ReminderInstanceRow(
      id: data.id.present ? data.id.value : this.id,
      reminderId: data.reminderId.present
          ? data.reminderId.value
          : this.reminderId,
      scheduledForMicros: data.scheduledForMicros.present
          ? data.scheduledForMicros.value
          : this.scheduledForMicros,
      status: data.status.present ? data.status.value : this.status,
      snoozedUntilMicros: data.snoozedUntilMicros.present
          ? data.snoozedUntilMicros.value
          : this.snoozedUntilMicros,
      actedAtMicros: data.actedAtMicros.present
          ? data.actedAtMicros.value
          : this.actedAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderInstanceRow(')
          ..write('id: $id, ')
          ..write('reminderId: $reminderId, ')
          ..write('scheduledForMicros: $scheduledForMicros, ')
          ..write('status: $status, ')
          ..write('snoozedUntilMicros: $snoozedUntilMicros, ')
          ..write('actedAtMicros: $actedAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reminderId,
    scheduledForMicros,
    status,
    snoozedUntilMicros,
    actedAtMicros,
    updatedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderInstanceRow &&
          other.id == this.id &&
          other.reminderId == this.reminderId &&
          other.scheduledForMicros == this.scheduledForMicros &&
          other.status == this.status &&
          other.snoozedUntilMicros == this.snoozedUntilMicros &&
          other.actedAtMicros == this.actedAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros);
}

class ReminderInstancesCompanion extends UpdateCompanion<ReminderInstanceRow> {
  final Value<int> id;
  final Value<int> reminderId;
  final Value<int> scheduledForMicros;
  final Value<String> status;
  final Value<int?> snoozedUntilMicros;
  final Value<int?> actedAtMicros;
  final Value<int> updatedAtMicros;
  const ReminderInstancesCompanion({
    this.id = const Value.absent(),
    this.reminderId = const Value.absent(),
    this.scheduledForMicros = const Value.absent(),
    this.status = const Value.absent(),
    this.snoozedUntilMicros = const Value.absent(),
    this.actedAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
  });
  ReminderInstancesCompanion.insert({
    this.id = const Value.absent(),
    required int reminderId,
    required int scheduledForMicros,
    required String status,
    this.snoozedUntilMicros = const Value.absent(),
    this.actedAtMicros = const Value.absent(),
    required int updatedAtMicros,
  }) : reminderId = Value(reminderId),
       scheduledForMicros = Value(scheduledForMicros),
       status = Value(status),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<ReminderInstanceRow> custom({
    Expression<int>? id,
    Expression<int>? reminderId,
    Expression<int>? scheduledForMicros,
    Expression<String>? status,
    Expression<int>? snoozedUntilMicros,
    Expression<int>? actedAtMicros,
    Expression<int>? updatedAtMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reminderId != null) 'reminder_id': reminderId,
      if (scheduledForMicros != null)
        'scheduled_for_micros': scheduledForMicros,
      if (status != null) 'status': status,
      if (snoozedUntilMicros != null)
        'snoozed_until_micros': snoozedUntilMicros,
      if (actedAtMicros != null) 'acted_at_micros': actedAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
    });
  }

  ReminderInstancesCompanion copyWith({
    Value<int>? id,
    Value<int>? reminderId,
    Value<int>? scheduledForMicros,
    Value<String>? status,
    Value<int?>? snoozedUntilMicros,
    Value<int?>? actedAtMicros,
    Value<int>? updatedAtMicros,
  }) {
    return ReminderInstancesCompanion(
      id: id ?? this.id,
      reminderId: reminderId ?? this.reminderId,
      scheduledForMicros: scheduledForMicros ?? this.scheduledForMicros,
      status: status ?? this.status,
      snoozedUntilMicros: snoozedUntilMicros ?? this.snoozedUntilMicros,
      actedAtMicros: actedAtMicros ?? this.actedAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reminderId.present) {
      map['reminder_id'] = Variable<int>(reminderId.value);
    }
    if (scheduledForMicros.present) {
      map['scheduled_for_micros'] = Variable<int>(scheduledForMicros.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (snoozedUntilMicros.present) {
      map['snoozed_until_micros'] = Variable<int>(snoozedUntilMicros.value);
    }
    if (actedAtMicros.present) {
      map['acted_at_micros'] = Variable<int>(actedAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderInstancesCompanion(')
          ..write('id: $id, ')
          ..write('reminderId: $reminderId, ')
          ..write('scheduledForMicros: $scheduledForMicros, ')
          ..write('status: $status, ')
          ..write('snoozedUntilMicros: $snoozedUntilMicros, ')
          ..write('actedAtMicros: $actedAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }
}

class $DeferredQueueTable extends DeferredQueue
    with TableInfo<$DeferredQueueTable, DeferredQueueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeferredQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _reminderIdMeta = const VerificationMeta(
    'reminderId',
  );
  @override
  late final GeneratedColumn<int> reminderId = GeneratedColumn<int>(
    'reminder_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instanceIdMeta = const VerificationMeta(
    'instanceId',
  );
  @override
  late final GeneratedColumn<int> instanceId = GeneratedColumn<int>(
    'instance_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queuedAtMicrosMeta = const VerificationMeta(
    'queuedAtMicros',
  );
  @override
  late final GeneratedColumn<int> queuedAtMicros = GeneratedColumn<int>(
    'queued_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMicrosMeta = const VerificationMeta(
    'expiresAtMicros',
  );
  @override
  late final GeneratedColumn<int> expiresAtMicros = GeneratedColumn<int>(
    'expires_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resurfacedAtMicrosMeta =
      const VerificationMeta('resurfacedAtMicros');
  @override
  late final GeneratedColumn<int> resurfacedAtMicros = GeneratedColumn<int>(
    'resurfaced_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reminderId,
    instanceId,
    title,
    message,
    reason,
    status,
    queuedAtMicros,
    expiresAtMicros,
    resurfacedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deferred_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeferredQueueRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reminder_id')) {
      context.handle(
        _reminderIdMeta,
        reminderId.isAcceptableOrUnknown(data['reminder_id']!, _reminderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderIdMeta);
    }
    if (data.containsKey('instance_id')) {
      context.handle(
        _instanceIdMeta,
        instanceId.isAcceptableOrUnknown(data['instance_id']!, _instanceIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('queued_at_micros')) {
      context.handle(
        _queuedAtMicrosMeta,
        queuedAtMicros.isAcceptableOrUnknown(
          data['queued_at_micros']!,
          _queuedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMicrosMeta);
    }
    if (data.containsKey('expires_at_micros')) {
      context.handle(
        _expiresAtMicrosMeta,
        expiresAtMicros.isAcceptableOrUnknown(
          data['expires_at_micros']!,
          _expiresAtMicrosMeta,
        ),
      );
    }
    if (data.containsKey('resurfaced_at_micros')) {
      context.handle(
        _resurfacedAtMicrosMeta,
        resurfacedAtMicros.isAcceptableOrUnknown(
          data['resurfaced_at_micros']!,
          _resurfacedAtMicrosMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeferredQueueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeferredQueueRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      reminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_id'],
      )!,
      instanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}instance_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      queuedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queued_at_micros'],
      )!,
      expiresAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at_micros'],
      ),
      resurfacedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resurfaced_at_micros'],
      ),
    );
  }

  @override
  $DeferredQueueTable createAlias(String alias) {
    return $DeferredQueueTable(attachedDatabase, alias);
  }
}

class DeferredQueueRow extends DataClass
    implements Insertable<DeferredQueueRow> {
  final int id;
  final int reminderId;
  final int? instanceId;
  final String title;
  final String message;
  final String reason;
  final String status;
  final int queuedAtMicros;
  final int? expiresAtMicros;
  final int? resurfacedAtMicros;
  const DeferredQueueRow({
    required this.id,
    required this.reminderId,
    this.instanceId,
    required this.title,
    required this.message,
    required this.reason,
    required this.status,
    required this.queuedAtMicros,
    this.expiresAtMicros,
    this.resurfacedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reminder_id'] = Variable<int>(reminderId);
    if (!nullToAbsent || instanceId != null) {
      map['instance_id'] = Variable<int>(instanceId);
    }
    map['title'] = Variable<String>(title);
    map['message'] = Variable<String>(message);
    map['reason'] = Variable<String>(reason);
    map['status'] = Variable<String>(status);
    map['queued_at_micros'] = Variable<int>(queuedAtMicros);
    if (!nullToAbsent || expiresAtMicros != null) {
      map['expires_at_micros'] = Variable<int>(expiresAtMicros);
    }
    if (!nullToAbsent || resurfacedAtMicros != null) {
      map['resurfaced_at_micros'] = Variable<int>(resurfacedAtMicros);
    }
    return map;
  }

  DeferredQueueCompanion toCompanion(bool nullToAbsent) {
    return DeferredQueueCompanion(
      id: Value(id),
      reminderId: Value(reminderId),
      instanceId: instanceId == null && nullToAbsent
          ? const Value.absent()
          : Value(instanceId),
      title: Value(title),
      message: Value(message),
      reason: Value(reason),
      status: Value(status),
      queuedAtMicros: Value(queuedAtMicros),
      expiresAtMicros: expiresAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAtMicros),
      resurfacedAtMicros: resurfacedAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(resurfacedAtMicros),
    );
  }

  factory DeferredQueueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeferredQueueRow(
      id: serializer.fromJson<int>(json['id']),
      reminderId: serializer.fromJson<int>(json['reminderId']),
      instanceId: serializer.fromJson<int?>(json['instanceId']),
      title: serializer.fromJson<String>(json['title']),
      message: serializer.fromJson<String>(json['message']),
      reason: serializer.fromJson<String>(json['reason']),
      status: serializer.fromJson<String>(json['status']),
      queuedAtMicros: serializer.fromJson<int>(json['queuedAtMicros']),
      expiresAtMicros: serializer.fromJson<int?>(json['expiresAtMicros']),
      resurfacedAtMicros: serializer.fromJson<int?>(json['resurfacedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reminderId': serializer.toJson<int>(reminderId),
      'instanceId': serializer.toJson<int?>(instanceId),
      'title': serializer.toJson<String>(title),
      'message': serializer.toJson<String>(message),
      'reason': serializer.toJson<String>(reason),
      'status': serializer.toJson<String>(status),
      'queuedAtMicros': serializer.toJson<int>(queuedAtMicros),
      'expiresAtMicros': serializer.toJson<int?>(expiresAtMicros),
      'resurfacedAtMicros': serializer.toJson<int?>(resurfacedAtMicros),
    };
  }

  DeferredQueueRow copyWith({
    int? id,
    int? reminderId,
    Value<int?> instanceId = const Value.absent(),
    String? title,
    String? message,
    String? reason,
    String? status,
    int? queuedAtMicros,
    Value<int?> expiresAtMicros = const Value.absent(),
    Value<int?> resurfacedAtMicros = const Value.absent(),
  }) => DeferredQueueRow(
    id: id ?? this.id,
    reminderId: reminderId ?? this.reminderId,
    instanceId: instanceId.present ? instanceId.value : this.instanceId,
    title: title ?? this.title,
    message: message ?? this.message,
    reason: reason ?? this.reason,
    status: status ?? this.status,
    queuedAtMicros: queuedAtMicros ?? this.queuedAtMicros,
    expiresAtMicros: expiresAtMicros.present
        ? expiresAtMicros.value
        : this.expiresAtMicros,
    resurfacedAtMicros: resurfacedAtMicros.present
        ? resurfacedAtMicros.value
        : this.resurfacedAtMicros,
  );
  DeferredQueueRow copyWithCompanion(DeferredQueueCompanion data) {
    return DeferredQueueRow(
      id: data.id.present ? data.id.value : this.id,
      reminderId: data.reminderId.present
          ? data.reminderId.value
          : this.reminderId,
      instanceId: data.instanceId.present
          ? data.instanceId.value
          : this.instanceId,
      title: data.title.present ? data.title.value : this.title,
      message: data.message.present ? data.message.value : this.message,
      reason: data.reason.present ? data.reason.value : this.reason,
      status: data.status.present ? data.status.value : this.status,
      queuedAtMicros: data.queuedAtMicros.present
          ? data.queuedAtMicros.value
          : this.queuedAtMicros,
      expiresAtMicros: data.expiresAtMicros.present
          ? data.expiresAtMicros.value
          : this.expiresAtMicros,
      resurfacedAtMicros: data.resurfacedAtMicros.present
          ? data.resurfacedAtMicros.value
          : this.resurfacedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeferredQueueRow(')
          ..write('id: $id, ')
          ..write('reminderId: $reminderId, ')
          ..write('instanceId: $instanceId, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('queuedAtMicros: $queuedAtMicros, ')
          ..write('expiresAtMicros: $expiresAtMicros, ')
          ..write('resurfacedAtMicros: $resurfacedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reminderId,
    instanceId,
    title,
    message,
    reason,
    status,
    queuedAtMicros,
    expiresAtMicros,
    resurfacedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeferredQueueRow &&
          other.id == this.id &&
          other.reminderId == this.reminderId &&
          other.instanceId == this.instanceId &&
          other.title == this.title &&
          other.message == this.message &&
          other.reason == this.reason &&
          other.status == this.status &&
          other.queuedAtMicros == this.queuedAtMicros &&
          other.expiresAtMicros == this.expiresAtMicros &&
          other.resurfacedAtMicros == this.resurfacedAtMicros);
}

class DeferredQueueCompanion extends UpdateCompanion<DeferredQueueRow> {
  final Value<int> id;
  final Value<int> reminderId;
  final Value<int?> instanceId;
  final Value<String> title;
  final Value<String> message;
  final Value<String> reason;
  final Value<String> status;
  final Value<int> queuedAtMicros;
  final Value<int?> expiresAtMicros;
  final Value<int?> resurfacedAtMicros;
  const DeferredQueueCompanion({
    this.id = const Value.absent(),
    this.reminderId = const Value.absent(),
    this.instanceId = const Value.absent(),
    this.title = const Value.absent(),
    this.message = const Value.absent(),
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    this.queuedAtMicros = const Value.absent(),
    this.expiresAtMicros = const Value.absent(),
    this.resurfacedAtMicros = const Value.absent(),
  });
  DeferredQueueCompanion.insert({
    this.id = const Value.absent(),
    required int reminderId,
    this.instanceId = const Value.absent(),
    required String title,
    this.message = const Value.absent(),
    required String reason,
    required String status,
    required int queuedAtMicros,
    this.expiresAtMicros = const Value.absent(),
    this.resurfacedAtMicros = const Value.absent(),
  }) : reminderId = Value(reminderId),
       title = Value(title),
       reason = Value(reason),
       status = Value(status),
       queuedAtMicros = Value(queuedAtMicros);
  static Insertable<DeferredQueueRow> custom({
    Expression<int>? id,
    Expression<int>? reminderId,
    Expression<int>? instanceId,
    Expression<String>? title,
    Expression<String>? message,
    Expression<String>? reason,
    Expression<String>? status,
    Expression<int>? queuedAtMicros,
    Expression<int>? expiresAtMicros,
    Expression<int>? resurfacedAtMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reminderId != null) 'reminder_id': reminderId,
      if (instanceId != null) 'instance_id': instanceId,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (reason != null) 'reason': reason,
      if (status != null) 'status': status,
      if (queuedAtMicros != null) 'queued_at_micros': queuedAtMicros,
      if (expiresAtMicros != null) 'expires_at_micros': expiresAtMicros,
      if (resurfacedAtMicros != null)
        'resurfaced_at_micros': resurfacedAtMicros,
    });
  }

  DeferredQueueCompanion copyWith({
    Value<int>? id,
    Value<int>? reminderId,
    Value<int?>? instanceId,
    Value<String>? title,
    Value<String>? message,
    Value<String>? reason,
    Value<String>? status,
    Value<int>? queuedAtMicros,
    Value<int?>? expiresAtMicros,
    Value<int?>? resurfacedAtMicros,
  }) {
    return DeferredQueueCompanion(
      id: id ?? this.id,
      reminderId: reminderId ?? this.reminderId,
      instanceId: instanceId ?? this.instanceId,
      title: title ?? this.title,
      message: message ?? this.message,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      queuedAtMicros: queuedAtMicros ?? this.queuedAtMicros,
      expiresAtMicros: expiresAtMicros ?? this.expiresAtMicros,
      resurfacedAtMicros: resurfacedAtMicros ?? this.resurfacedAtMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reminderId.present) {
      map['reminder_id'] = Variable<int>(reminderId.value);
    }
    if (instanceId.present) {
      map['instance_id'] = Variable<int>(instanceId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (queuedAtMicros.present) {
      map['queued_at_micros'] = Variable<int>(queuedAtMicros.value);
    }
    if (expiresAtMicros.present) {
      map['expires_at_micros'] = Variable<int>(expiresAtMicros.value);
    }
    if (resurfacedAtMicros.present) {
      map['resurfaced_at_micros'] = Variable<int>(resurfacedAtMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeferredQueueCompanion(')
          ..write('id: $id, ')
          ..write('reminderId: $reminderId, ')
          ..write('instanceId: $instanceId, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('queuedAtMicros: $queuedAtMicros, ')
          ..write('expiresAtMicros: $expiresAtMicros, ')
          ..write('resurfacedAtMicros: $resurfacedAtMicros')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, NoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    content,
    isPinned,
    createdAtMicros,
    updatedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class NoteRow extends DataClass implements Insertable<NoteRow> {
  final int id;
  final String title;
  final String content;
  final bool isPinned;
  final int createdAtMicros;
  final int updatedAtMicros;
  const NoteRow({
    required this.id,
    required this.title,
    required this.content,
    required this.isPinned,
    required this.createdAtMicros,
    required this.updatedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      isPinned: Value(isPinned),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
    );
  }

  factory NoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'isPinned': serializer.toJson<bool>(isPinned),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
    };
  }

  NoteRow copyWith({
    int? id,
    String? title,
    String? content,
    bool? isPinned,
    int? createdAtMicros,
    int? updatedAtMicros,
  }) => NoteRow(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    isPinned: isPinned ?? this.isPinned,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
  );
  NoteRow copyWithCompanion(NotesCompanion data) {
    return NoteRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('isPinned: $isPinned, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    content,
    isPinned,
    createdAtMicros,
    updatedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.isPinned == this.isPinned &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros);
}

class NotesCompanion extends UpdateCompanion<NoteRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> content;
  final Value<bool> isPinned;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
  });
  NotesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.content = const Value.absent(),
    this.isPinned = const Value.absent(),
    required int createdAtMicros,
    required int updatedAtMicros,
  }) : title = Value(title),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<NoteRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<bool>? isPinned,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (isPinned != null) 'is_pinned': isPinned,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
    });
  }

  NotesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? content,
    Value<bool>? isPinned,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isPinned: isPinned ?? this.isPinned,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('isPinned: $isPinned, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }
}

class $TimersTable extends Timers with TableInfo<$TimersTable, TimerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainingSecondsMeta = const VerificationMeta(
    'remainingSeconds',
  );
  @override
  late final GeneratedColumn<int> remainingSeconds = GeneratedColumn<int>(
    'remaining_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMicrosMeta = const VerificationMeta(
    'startedAtMicros',
  );
  @override
  late final GeneratedColumn<int> startedAtMicros = GeneratedColumn<int>(
    'started_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMicrosMeta = const VerificationMeta(
    'endsAtMicros',
  );
  @override
  late final GeneratedColumn<int> endsAtMicros = GeneratedColumn<int>(
    'ends_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    durationSeconds,
    remainingSeconds,
    status,
    startedAtMicros,
    endsAtMicros,
    createdAtMicros,
    updatedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timers';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('remaining_seconds')) {
      context.handle(
        _remainingSecondsMeta,
        remainingSeconds.isAcceptableOrUnknown(
          data['remaining_seconds']!,
          _remainingSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingSecondsMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_at_micros')) {
      context.handle(
        _startedAtMicrosMeta,
        startedAtMicros.isAcceptableOrUnknown(
          data['started_at_micros']!,
          _startedAtMicrosMeta,
        ),
      );
    }
    if (data.containsKey('ends_at_micros')) {
      context.handle(
        _endsAtMicrosMeta,
        endsAtMicros.isAcceptableOrUnknown(
          data['ends_at_micros']!,
          _endsAtMicrosMeta,
        ),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      remainingSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remaining_seconds'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_micros'],
      ),
      endsAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ends_at_micros'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
    );
  }

  @override
  $TimersTable createAlias(String alias) {
    return $TimersTable(attachedDatabase, alias);
  }
}

class TimerRow extends DataClass implements Insertable<TimerRow> {
  final int id;
  final String label;
  final int durationSeconds;
  final int remainingSeconds;
  final String status;
  final int? startedAtMicros;
  final int? endsAtMicros;
  final int createdAtMicros;
  final int updatedAtMicros;
  const TimerRow({
    required this.id,
    required this.label,
    required this.durationSeconds,
    required this.remainingSeconds,
    required this.status,
    this.startedAtMicros,
    this.endsAtMicros,
    required this.createdAtMicros,
    required this.updatedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['remaining_seconds'] = Variable<int>(remainingSeconds);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || startedAtMicros != null) {
      map['started_at_micros'] = Variable<int>(startedAtMicros);
    }
    if (!nullToAbsent || endsAtMicros != null) {
      map['ends_at_micros'] = Variable<int>(endsAtMicros);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    return map;
  }

  TimersCompanion toCompanion(bool nullToAbsent) {
    return TimersCompanion(
      id: Value(id),
      label: Value(label),
      durationSeconds: Value(durationSeconds),
      remainingSeconds: Value(remainingSeconds),
      status: Value(status),
      startedAtMicros: startedAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAtMicros),
      endsAtMicros: endsAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAtMicros),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
    );
  }

  factory TimerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimerRow(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      remainingSeconds: serializer.fromJson<int>(json['remainingSeconds']),
      status: serializer.fromJson<String>(json['status']),
      startedAtMicros: serializer.fromJson<int?>(json['startedAtMicros']),
      endsAtMicros: serializer.fromJson<int?>(json['endsAtMicros']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'remainingSeconds': serializer.toJson<int>(remainingSeconds),
      'status': serializer.toJson<String>(status),
      'startedAtMicros': serializer.toJson<int?>(startedAtMicros),
      'endsAtMicros': serializer.toJson<int?>(endsAtMicros),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
    };
  }

  TimerRow copyWith({
    int? id,
    String? label,
    int? durationSeconds,
    int? remainingSeconds,
    String? status,
    Value<int?> startedAtMicros = const Value.absent(),
    Value<int?> endsAtMicros = const Value.absent(),
    int? createdAtMicros,
    int? updatedAtMicros,
  }) => TimerRow(
    id: id ?? this.id,
    label: label ?? this.label,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    status: status ?? this.status,
    startedAtMicros: startedAtMicros.present
        ? startedAtMicros.value
        : this.startedAtMicros,
    endsAtMicros: endsAtMicros.present ? endsAtMicros.value : this.endsAtMicros,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
  );
  TimerRow copyWithCompanion(TimersCompanion data) {
    return TimerRow(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      remainingSeconds: data.remainingSeconds.present
          ? data.remainingSeconds.value
          : this.remainingSeconds,
      status: data.status.present ? data.status.value : this.status,
      startedAtMicros: data.startedAtMicros.present
          ? data.startedAtMicros.value
          : this.startedAtMicros,
      endsAtMicros: data.endsAtMicros.present
          ? data.endsAtMicros.value
          : this.endsAtMicros,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimerRow(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('remainingSeconds: $remainingSeconds, ')
          ..write('status: $status, ')
          ..write('startedAtMicros: $startedAtMicros, ')
          ..write('endsAtMicros: $endsAtMicros, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    durationSeconds,
    remainingSeconds,
    status,
    startedAtMicros,
    endsAtMicros,
    createdAtMicros,
    updatedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimerRow &&
          other.id == this.id &&
          other.label == this.label &&
          other.durationSeconds == this.durationSeconds &&
          other.remainingSeconds == this.remainingSeconds &&
          other.status == this.status &&
          other.startedAtMicros == this.startedAtMicros &&
          other.endsAtMicros == this.endsAtMicros &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros);
}

class TimersCompanion extends UpdateCompanion<TimerRow> {
  final Value<int> id;
  final Value<String> label;
  final Value<int> durationSeconds;
  final Value<int> remainingSeconds;
  final Value<String> status;
  final Value<int?> startedAtMicros;
  final Value<int?> endsAtMicros;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  const TimersCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.remainingSeconds = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAtMicros = const Value.absent(),
    this.endsAtMicros = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
  });
  TimersCompanion.insert({
    this.id = const Value.absent(),
    required String label,
    required int durationSeconds,
    required int remainingSeconds,
    required String status,
    this.startedAtMicros = const Value.absent(),
    this.endsAtMicros = const Value.absent(),
    required int createdAtMicros,
    required int updatedAtMicros,
  }) : label = Value(label),
       durationSeconds = Value(durationSeconds),
       remainingSeconds = Value(remainingSeconds),
       status = Value(status),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<TimerRow> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<int>? durationSeconds,
    Expression<int>? remainingSeconds,
    Expression<String>? status,
    Expression<int>? startedAtMicros,
    Expression<int>? endsAtMicros,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (remainingSeconds != null) 'remaining_seconds': remainingSeconds,
      if (status != null) 'status': status,
      if (startedAtMicros != null) 'started_at_micros': startedAtMicros,
      if (endsAtMicros != null) 'ends_at_micros': endsAtMicros,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
    });
  }

  TimersCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<int>? durationSeconds,
    Value<int>? remainingSeconds,
    Value<String>? status,
    Value<int?>? startedAtMicros,
    Value<int?>? endsAtMicros,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
  }) {
    return TimersCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      status: status ?? this.status,
      startedAtMicros: startedAtMicros ?? this.startedAtMicros,
      endsAtMicros: endsAtMicros ?? this.endsAtMicros,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (remainingSeconds.present) {
      map['remaining_seconds'] = Variable<int>(remainingSeconds.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAtMicros.present) {
      map['started_at_micros'] = Variable<int>(startedAtMicros.value);
    }
    if (endsAtMicros.present) {
      map['ends_at_micros'] = Variable<int>(endsAtMicros.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimersCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('remainingSeconds: $remainingSeconds, ')
          ..write('status: $status, ')
          ..write('startedAtMicros: $startedAtMicros, ')
          ..write('endsAtMicros: $endsAtMicros, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }
}

class $MedsTable extends Meds with TableInfo<$MedsTable, MedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dosageMeta = const VerificationMeta('dosage');
  @override
  late final GeneratedColumn<String> dosage = GeneratedColumn<String>(
    'dosage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _scheduleMinutesOfDayMeta =
      const VerificationMeta('scheduleMinutesOfDay');
  @override
  late final GeneratedColumn<String> scheduleMinutesOfDay =
      GeneratedColumn<String>(
        'schedule_minutes_of_day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _repeatDaysMeta = const VerificationMeta(
    'repeatDays',
  );
  @override
  late final GeneratedColumn<String> repeatDays = GeneratedColumn<String>(
    'repeat_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastTakenAtMicrosMeta = const VerificationMeta(
    'lastTakenAtMicros',
  );
  @override
  late final GeneratedColumn<int> lastTakenAtMicros = GeneratedColumn<int>(
    'last_taken_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    dosage,
    notes,
    scheduleMinutesOfDay,
    repeatDays,
    enabled,
    lastTakenAtMicros,
    createdAtMicros,
    updatedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meds';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dosage')) {
      context.handle(
        _dosageMeta,
        dosage.isAcceptableOrUnknown(data['dosage']!, _dosageMeta),
      );
    } else if (isInserting) {
      context.missing(_dosageMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('schedule_minutes_of_day')) {
      context.handle(
        _scheduleMinutesOfDayMeta,
        scheduleMinutesOfDay.isAcceptableOrUnknown(
          data['schedule_minutes_of_day']!,
          _scheduleMinutesOfDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleMinutesOfDayMeta);
    }
    if (data.containsKey('repeat_days')) {
      context.handle(
        _repeatDaysMeta,
        repeatDays.isAcceptableOrUnknown(data['repeat_days']!, _repeatDaysMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('last_taken_at_micros')) {
      context.handle(
        _lastTakenAtMicrosMeta,
        lastTakenAtMicros.isAcceptableOrUnknown(
          data['last_taken_at_micros']!,
          _lastTakenAtMicrosMeta,
        ),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dosage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosage'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      scheduleMinutesOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_minutes_of_day'],
      )!,
      repeatDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_days'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      lastTakenAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_taken_at_micros'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
    );
  }

  @override
  $MedsTable createAlias(String alias) {
    return $MedsTable(attachedDatabase, alias);
  }
}

class MedRow extends DataClass implements Insertable<MedRow> {
  final int id;
  final String name;
  final String dosage;
  final String notes;
  final String scheduleMinutesOfDay;
  final String repeatDays;
  final bool enabled;
  final int? lastTakenAtMicros;
  final int createdAtMicros;
  final int updatedAtMicros;
  const MedRow({
    required this.id,
    required this.name,
    required this.dosage,
    required this.notes,
    required this.scheduleMinutesOfDay,
    required this.repeatDays,
    required this.enabled,
    this.lastTakenAtMicros,
    required this.createdAtMicros,
    required this.updatedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['dosage'] = Variable<String>(dosage);
    map['notes'] = Variable<String>(notes);
    map['schedule_minutes_of_day'] = Variable<String>(scheduleMinutesOfDay);
    map['repeat_days'] = Variable<String>(repeatDays);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || lastTakenAtMicros != null) {
      map['last_taken_at_micros'] = Variable<int>(lastTakenAtMicros);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    return map;
  }

  MedsCompanion toCompanion(bool nullToAbsent) {
    return MedsCompanion(
      id: Value(id),
      name: Value(name),
      dosage: Value(dosage),
      notes: Value(notes),
      scheduleMinutesOfDay: Value(scheduleMinutesOfDay),
      repeatDays: Value(repeatDays),
      enabled: Value(enabled),
      lastTakenAtMicros: lastTakenAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(lastTakenAtMicros),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
    );
  }

  factory MedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      dosage: serializer.fromJson<String>(json['dosage']),
      notes: serializer.fromJson<String>(json['notes']),
      scheduleMinutesOfDay: serializer.fromJson<String>(
        json['scheduleMinutesOfDay'],
      ),
      repeatDays: serializer.fromJson<String>(json['repeatDays']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      lastTakenAtMicros: serializer.fromJson<int?>(json['lastTakenAtMicros']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'dosage': serializer.toJson<String>(dosage),
      'notes': serializer.toJson<String>(notes),
      'scheduleMinutesOfDay': serializer.toJson<String>(scheduleMinutesOfDay),
      'repeatDays': serializer.toJson<String>(repeatDays),
      'enabled': serializer.toJson<bool>(enabled),
      'lastTakenAtMicros': serializer.toJson<int?>(lastTakenAtMicros),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
    };
  }

  MedRow copyWith({
    int? id,
    String? name,
    String? dosage,
    String? notes,
    String? scheduleMinutesOfDay,
    String? repeatDays,
    bool? enabled,
    Value<int?> lastTakenAtMicros = const Value.absent(),
    int? createdAtMicros,
    int? updatedAtMicros,
  }) => MedRow(
    id: id ?? this.id,
    name: name ?? this.name,
    dosage: dosage ?? this.dosage,
    notes: notes ?? this.notes,
    scheduleMinutesOfDay: scheduleMinutesOfDay ?? this.scheduleMinutesOfDay,
    repeatDays: repeatDays ?? this.repeatDays,
    enabled: enabled ?? this.enabled,
    lastTakenAtMicros: lastTakenAtMicros.present
        ? lastTakenAtMicros.value
        : this.lastTakenAtMicros,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
  );
  MedRow copyWithCompanion(MedsCompanion data) {
    return MedRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      dosage: data.dosage.present ? data.dosage.value : this.dosage,
      notes: data.notes.present ? data.notes.value : this.notes,
      scheduleMinutesOfDay: data.scheduleMinutesOfDay.present
          ? data.scheduleMinutesOfDay.value
          : this.scheduleMinutesOfDay,
      repeatDays: data.repeatDays.present
          ? data.repeatDays.value
          : this.repeatDays,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      lastTakenAtMicros: data.lastTakenAtMicros.present
          ? data.lastTakenAtMicros.value
          : this.lastTakenAtMicros,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dosage: $dosage, ')
          ..write('notes: $notes, ')
          ..write('scheduleMinutesOfDay: $scheduleMinutesOfDay, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('enabled: $enabled, ')
          ..write('lastTakenAtMicros: $lastTakenAtMicros, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dosage,
    notes,
    scheduleMinutesOfDay,
    repeatDays,
    enabled,
    lastTakenAtMicros,
    createdAtMicros,
    updatedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.dosage == this.dosage &&
          other.notes == this.notes &&
          other.scheduleMinutesOfDay == this.scheduleMinutesOfDay &&
          other.repeatDays == this.repeatDays &&
          other.enabled == this.enabled &&
          other.lastTakenAtMicros == this.lastTakenAtMicros &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros);
}

class MedsCompanion extends UpdateCompanion<MedRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> dosage;
  final Value<String> notes;
  final Value<String> scheduleMinutesOfDay;
  final Value<String> repeatDays;
  final Value<bool> enabled;
  final Value<int?> lastTakenAtMicros;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  const MedsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.dosage = const Value.absent(),
    this.notes = const Value.absent(),
    this.scheduleMinutesOfDay = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.enabled = const Value.absent(),
    this.lastTakenAtMicros = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
  });
  MedsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String dosage,
    this.notes = const Value.absent(),
    required String scheduleMinutesOfDay,
    this.repeatDays = const Value.absent(),
    this.enabled = const Value.absent(),
    this.lastTakenAtMicros = const Value.absent(),
    required int createdAtMicros,
    required int updatedAtMicros,
  }) : name = Value(name),
       dosage = Value(dosage),
       scheduleMinutesOfDay = Value(scheduleMinutesOfDay),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<MedRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? dosage,
    Expression<String>? notes,
    Expression<String>? scheduleMinutesOfDay,
    Expression<String>? repeatDays,
    Expression<bool>? enabled,
    Expression<int>? lastTakenAtMicros,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (dosage != null) 'dosage': dosage,
      if (notes != null) 'notes': notes,
      if (scheduleMinutesOfDay != null)
        'schedule_minutes_of_day': scheduleMinutesOfDay,
      if (repeatDays != null) 'repeat_days': repeatDays,
      if (enabled != null) 'enabled': enabled,
      if (lastTakenAtMicros != null) 'last_taken_at_micros': lastTakenAtMicros,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
    });
  }

  MedsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? dosage,
    Value<String>? notes,
    Value<String>? scheduleMinutesOfDay,
    Value<String>? repeatDays,
    Value<bool>? enabled,
    Value<int?>? lastTakenAtMicros,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
  }) {
    return MedsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      notes: notes ?? this.notes,
      scheduleMinutesOfDay: scheduleMinutesOfDay ?? this.scheduleMinutesOfDay,
      repeatDays: repeatDays ?? this.repeatDays,
      enabled: enabled ?? this.enabled,
      lastTakenAtMicros: lastTakenAtMicros ?? this.lastTakenAtMicros,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dosage.present) {
      map['dosage'] = Variable<String>(dosage.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (scheduleMinutesOfDay.present) {
      map['schedule_minutes_of_day'] = Variable<String>(
        scheduleMinutesOfDay.value,
      );
    }
    if (repeatDays.present) {
      map['repeat_days'] = Variable<String>(repeatDays.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (lastTakenAtMicros.present) {
      map['last_taken_at_micros'] = Variable<int>(lastTakenAtMicros.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dosage: $dosage, ')
          ..write('notes: $notes, ')
          ..write('scheduleMinutesOfDay: $scheduleMinutesOfDay, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('enabled: $enabled, ')
          ..write('lastTakenAtMicros: $lastTakenAtMicros, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }
}

class $MedDoseLogsTable extends MedDoseLogs
    with TableInfo<$MedDoseLogsTable, MedDoseLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedDoseLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _medIdMeta = const VerificationMeta('medId');
  @override
  late final GeneratedColumn<int> medId = GeneratedColumn<int>(
    'med_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _doseIndexMeta = const VerificationMeta(
    'doseIndex',
  );
  @override
  late final GeneratedColumn<int> doseIndex = GeneratedColumn<int>(
    'dose_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledForMicrosMeta =
      const VerificationMeta('scheduledForMicros');
  @override
  late final GeneratedColumn<int> scheduledForMicros = GeneratedColumn<int>(
    'scheduled_for_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMicrosMeta = const VerificationMeta(
    'takenAtMicros',
  );
  @override
  late final GeneratedColumn<int> takenAtMicros = GeneratedColumn<int>(
    'taken_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    medId,
    doseIndex,
    scheduledForMicros,
    takenAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'med_dose_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedDoseLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('med_id')) {
      context.handle(
        _medIdMeta,
        medId.isAcceptableOrUnknown(data['med_id']!, _medIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medIdMeta);
    }
    if (data.containsKey('dose_index')) {
      context.handle(
        _doseIndexMeta,
        doseIndex.isAcceptableOrUnknown(data['dose_index']!, _doseIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_doseIndexMeta);
    }
    if (data.containsKey('scheduled_for_micros')) {
      context.handle(
        _scheduledForMicrosMeta,
        scheduledForMicros.isAcceptableOrUnknown(
          data['scheduled_for_micros']!,
          _scheduledForMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledForMicrosMeta);
    }
    if (data.containsKey('taken_at_micros')) {
      context.handle(
        _takenAtMicrosMeta,
        takenAtMicros.isAcceptableOrUnknown(
          data['taken_at_micros']!,
          _takenAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_takenAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedDoseLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedDoseLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      medId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}med_id'],
      )!,
      doseIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dose_index'],
      )!,
      scheduledForMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_for_micros'],
      )!,
      takenAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taken_at_micros'],
      )!,
    );
  }

  @override
  $MedDoseLogsTable createAlias(String alias) {
    return $MedDoseLogsTable(attachedDatabase, alias);
  }
}

class MedDoseLogRow extends DataClass implements Insertable<MedDoseLogRow> {
  final int id;
  final int medId;
  final int doseIndex;
  final int scheduledForMicros;
  final int takenAtMicros;
  const MedDoseLogRow({
    required this.id,
    required this.medId,
    required this.doseIndex,
    required this.scheduledForMicros,
    required this.takenAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['med_id'] = Variable<int>(medId);
    map['dose_index'] = Variable<int>(doseIndex);
    map['scheduled_for_micros'] = Variable<int>(scheduledForMicros);
    map['taken_at_micros'] = Variable<int>(takenAtMicros);
    return map;
  }

  MedDoseLogsCompanion toCompanion(bool nullToAbsent) {
    return MedDoseLogsCompanion(
      id: Value(id),
      medId: Value(medId),
      doseIndex: Value(doseIndex),
      scheduledForMicros: Value(scheduledForMicros),
      takenAtMicros: Value(takenAtMicros),
    );
  }

  factory MedDoseLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedDoseLogRow(
      id: serializer.fromJson<int>(json['id']),
      medId: serializer.fromJson<int>(json['medId']),
      doseIndex: serializer.fromJson<int>(json['doseIndex']),
      scheduledForMicros: serializer.fromJson<int>(json['scheduledForMicros']),
      takenAtMicros: serializer.fromJson<int>(json['takenAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'medId': serializer.toJson<int>(medId),
      'doseIndex': serializer.toJson<int>(doseIndex),
      'scheduledForMicros': serializer.toJson<int>(scheduledForMicros),
      'takenAtMicros': serializer.toJson<int>(takenAtMicros),
    };
  }

  MedDoseLogRow copyWith({
    int? id,
    int? medId,
    int? doseIndex,
    int? scheduledForMicros,
    int? takenAtMicros,
  }) => MedDoseLogRow(
    id: id ?? this.id,
    medId: medId ?? this.medId,
    doseIndex: doseIndex ?? this.doseIndex,
    scheduledForMicros: scheduledForMicros ?? this.scheduledForMicros,
    takenAtMicros: takenAtMicros ?? this.takenAtMicros,
  );
  MedDoseLogRow copyWithCompanion(MedDoseLogsCompanion data) {
    return MedDoseLogRow(
      id: data.id.present ? data.id.value : this.id,
      medId: data.medId.present ? data.medId.value : this.medId,
      doseIndex: data.doseIndex.present ? data.doseIndex.value : this.doseIndex,
      scheduledForMicros: data.scheduledForMicros.present
          ? data.scheduledForMicros.value
          : this.scheduledForMicros,
      takenAtMicros: data.takenAtMicros.present
          ? data.takenAtMicros.value
          : this.takenAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedDoseLogRow(')
          ..write('id: $id, ')
          ..write('medId: $medId, ')
          ..write('doseIndex: $doseIndex, ')
          ..write('scheduledForMicros: $scheduledForMicros, ')
          ..write('takenAtMicros: $takenAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, medId, doseIndex, scheduledForMicros, takenAtMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedDoseLogRow &&
          other.id == this.id &&
          other.medId == this.medId &&
          other.doseIndex == this.doseIndex &&
          other.scheduledForMicros == this.scheduledForMicros &&
          other.takenAtMicros == this.takenAtMicros);
}

class MedDoseLogsCompanion extends UpdateCompanion<MedDoseLogRow> {
  final Value<int> id;
  final Value<int> medId;
  final Value<int> doseIndex;
  final Value<int> scheduledForMicros;
  final Value<int> takenAtMicros;
  const MedDoseLogsCompanion({
    this.id = const Value.absent(),
    this.medId = const Value.absent(),
    this.doseIndex = const Value.absent(),
    this.scheduledForMicros = const Value.absent(),
    this.takenAtMicros = const Value.absent(),
  });
  MedDoseLogsCompanion.insert({
    this.id = const Value.absent(),
    required int medId,
    required int doseIndex,
    required int scheduledForMicros,
    required int takenAtMicros,
  }) : medId = Value(medId),
       doseIndex = Value(doseIndex),
       scheduledForMicros = Value(scheduledForMicros),
       takenAtMicros = Value(takenAtMicros);
  static Insertable<MedDoseLogRow> custom({
    Expression<int>? id,
    Expression<int>? medId,
    Expression<int>? doseIndex,
    Expression<int>? scheduledForMicros,
    Expression<int>? takenAtMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (medId != null) 'med_id': medId,
      if (doseIndex != null) 'dose_index': doseIndex,
      if (scheduledForMicros != null)
        'scheduled_for_micros': scheduledForMicros,
      if (takenAtMicros != null) 'taken_at_micros': takenAtMicros,
    });
  }

  MedDoseLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? medId,
    Value<int>? doseIndex,
    Value<int>? scheduledForMicros,
    Value<int>? takenAtMicros,
  }) {
    return MedDoseLogsCompanion(
      id: id ?? this.id,
      medId: medId ?? this.medId,
      doseIndex: doseIndex ?? this.doseIndex,
      scheduledForMicros: scheduledForMicros ?? this.scheduledForMicros,
      takenAtMicros: takenAtMicros ?? this.takenAtMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (medId.present) {
      map['med_id'] = Variable<int>(medId.value);
    }
    if (doseIndex.present) {
      map['dose_index'] = Variable<int>(doseIndex.value);
    }
    if (scheduledForMicros.present) {
      map['scheduled_for_micros'] = Variable<int>(scheduledForMicros.value);
    }
    if (takenAtMicros.present) {
      map['taken_at_micros'] = Variable<int>(takenAtMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedDoseLogsCompanion(')
          ..write('id: $id, ')
          ..write('medId: $medId, ')
          ..write('doseIndex: $doseIndex, ')
          ..write('scheduledForMicros: $scheduledForMicros, ')
          ..write('takenAtMicros: $takenAtMicros')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _eventDateMicrosMeta = const VerificationMeta(
    'eventDateMicros',
  );
  @override
  late final GeneratedColumn<int> eventDateMicros = GeneratedColumn<int>(
    'event_date_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBirthdayMeta = const VerificationMeta(
    'isBirthday',
  );
  @override
  late final GeneratedColumn<bool> isBirthday = GeneratedColumn<bool>(
    'is_birthday',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_birthday" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isAllDayMeta = const VerificationMeta(
    'isAllDay',
  );
  @override
  late final GeneratedColumn<bool> isAllDay = GeneratedColumn<bool>(
    'is_all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _recurYearlyMeta = const VerificationMeta(
    'recurYearly',
  );
  @override
  late final GeneratedColumn<bool> recurYearly = GeneratedColumn<bool>(
    'recur_yearly',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("recur_yearly" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _remindBeforeMinutesMeta =
      const VerificationMeta('remindBeforeMinutes');
  @override
  late final GeneratedColumn<int> remindBeforeMinutes = GeneratedColumn<int>(
    'remind_before_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _acknowledgedOccurrenceMicrosMeta =
      const VerificationMeta('acknowledgedOccurrenceMicros');
  @override
  late final GeneratedColumn<int> acknowledgedOccurrenceMicros =
      GeneratedColumn<int>(
        'acknowledged_occurrence_micros',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    description,
    eventDateMicros,
    isBirthday,
    isAllDay,
    recurYearly,
    remindBeforeMinutes,
    enabled,
    acknowledgedOccurrenceMicros,
    createdAtMicros,
    updatedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('event_date_micros')) {
      context.handle(
        _eventDateMicrosMeta,
        eventDateMicros.isAcceptableOrUnknown(
          data['event_date_micros']!,
          _eventDateMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_eventDateMicrosMeta);
    }
    if (data.containsKey('is_birthday')) {
      context.handle(
        _isBirthdayMeta,
        isBirthday.isAcceptableOrUnknown(data['is_birthday']!, _isBirthdayMeta),
      );
    }
    if (data.containsKey('is_all_day')) {
      context.handle(
        _isAllDayMeta,
        isAllDay.isAcceptableOrUnknown(data['is_all_day']!, _isAllDayMeta),
      );
    }
    if (data.containsKey('recur_yearly')) {
      context.handle(
        _recurYearlyMeta,
        recurYearly.isAcceptableOrUnknown(
          data['recur_yearly']!,
          _recurYearlyMeta,
        ),
      );
    }
    if (data.containsKey('remind_before_minutes')) {
      context.handle(
        _remindBeforeMinutesMeta,
        remindBeforeMinutes.isAcceptableOrUnknown(
          data['remind_before_minutes']!,
          _remindBeforeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('acknowledged_occurrence_micros')) {
      context.handle(
        _acknowledgedOccurrenceMicrosMeta,
        acknowledgedOccurrenceMicros.isAcceptableOrUnknown(
          data['acknowledged_occurrence_micros']!,
          _acknowledgedOccurrenceMicrosMeta,
        ),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      eventDateMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_date_micros'],
      )!,
      isBirthday: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_birthday'],
      )!,
      isAllDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_all_day'],
      )!,
      recurYearly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}recur_yearly'],
      )!,
      remindBeforeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_before_minutes'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      acknowledgedOccurrenceMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acknowledged_occurrence_micros'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final int id;
  final String title;
  final String description;
  final int eventDateMicros;
  final bool isBirthday;
  final bool isAllDay;
  final bool recurYearly;
  final int remindBeforeMinutes;
  final bool enabled;
  final int? acknowledgedOccurrenceMicros;
  final int createdAtMicros;
  final int updatedAtMicros;
  const EventRow({
    required this.id,
    required this.title,
    required this.description,
    required this.eventDateMicros,
    required this.isBirthday,
    required this.isAllDay,
    required this.recurYearly,
    required this.remindBeforeMinutes,
    required this.enabled,
    this.acknowledgedOccurrenceMicros,
    required this.createdAtMicros,
    required this.updatedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['event_date_micros'] = Variable<int>(eventDateMicros);
    map['is_birthday'] = Variable<bool>(isBirthday);
    map['is_all_day'] = Variable<bool>(isAllDay);
    map['recur_yearly'] = Variable<bool>(recurYearly);
    map['remind_before_minutes'] = Variable<int>(remindBeforeMinutes);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || acknowledgedOccurrenceMicros != null) {
      map['acknowledged_occurrence_micros'] = Variable<int>(
        acknowledgedOccurrenceMicros,
      );
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(description),
      eventDateMicros: Value(eventDateMicros),
      isBirthday: Value(isBirthday),
      isAllDay: Value(isAllDay),
      recurYearly: Value(recurYearly),
      remindBeforeMinutes: Value(remindBeforeMinutes),
      enabled: Value(enabled),
      acknowledgedOccurrenceMicros:
          acknowledgedOccurrenceMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(acknowledgedOccurrenceMicros),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      eventDateMicros: serializer.fromJson<int>(json['eventDateMicros']),
      isBirthday: serializer.fromJson<bool>(json['isBirthday']),
      isAllDay: serializer.fromJson<bool>(json['isAllDay']),
      recurYearly: serializer.fromJson<bool>(json['recurYearly']),
      remindBeforeMinutes: serializer.fromJson<int>(
        json['remindBeforeMinutes'],
      ),
      enabled: serializer.fromJson<bool>(json['enabled']),
      acknowledgedOccurrenceMicros: serializer.fromJson<int?>(
        json['acknowledgedOccurrenceMicros'],
      ),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'eventDateMicros': serializer.toJson<int>(eventDateMicros),
      'isBirthday': serializer.toJson<bool>(isBirthday),
      'isAllDay': serializer.toJson<bool>(isAllDay),
      'recurYearly': serializer.toJson<bool>(recurYearly),
      'remindBeforeMinutes': serializer.toJson<int>(remindBeforeMinutes),
      'enabled': serializer.toJson<bool>(enabled),
      'acknowledgedOccurrenceMicros': serializer.toJson<int?>(
        acknowledgedOccurrenceMicros,
      ),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
    };
  }

  EventRow copyWith({
    int? id,
    String? title,
    String? description,
    int? eventDateMicros,
    bool? isBirthday,
    bool? isAllDay,
    bool? recurYearly,
    int? remindBeforeMinutes,
    bool? enabled,
    Value<int?> acknowledgedOccurrenceMicros = const Value.absent(),
    int? createdAtMicros,
    int? updatedAtMicros,
  }) => EventRow(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    eventDateMicros: eventDateMicros ?? this.eventDateMicros,
    isBirthday: isBirthday ?? this.isBirthday,
    isAllDay: isAllDay ?? this.isAllDay,
    recurYearly: recurYearly ?? this.recurYearly,
    remindBeforeMinutes: remindBeforeMinutes ?? this.remindBeforeMinutes,
    enabled: enabled ?? this.enabled,
    acknowledgedOccurrenceMicros: acknowledgedOccurrenceMicros.present
        ? acknowledgedOccurrenceMicros.value
        : this.acknowledgedOccurrenceMicros,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
  );
  EventRow copyWithCompanion(EventsCompanion data) {
    return EventRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      eventDateMicros: data.eventDateMicros.present
          ? data.eventDateMicros.value
          : this.eventDateMicros,
      isBirthday: data.isBirthday.present
          ? data.isBirthday.value
          : this.isBirthday,
      isAllDay: data.isAllDay.present ? data.isAllDay.value : this.isAllDay,
      recurYearly: data.recurYearly.present
          ? data.recurYearly.value
          : this.recurYearly,
      remindBeforeMinutes: data.remindBeforeMinutes.present
          ? data.remindBeforeMinutes.value
          : this.remindBeforeMinutes,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      acknowledgedOccurrenceMicros: data.acknowledgedOccurrenceMicros.present
          ? data.acknowledgedOccurrenceMicros.value
          : this.acknowledgedOccurrenceMicros,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('eventDateMicros: $eventDateMicros, ')
          ..write('isBirthday: $isBirthday, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('recurYearly: $recurYearly, ')
          ..write('remindBeforeMinutes: $remindBeforeMinutes, ')
          ..write('enabled: $enabled, ')
          ..write(
            'acknowledgedOccurrenceMicros: $acknowledgedOccurrenceMicros, ',
          )
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    eventDateMicros,
    isBirthday,
    isAllDay,
    recurYearly,
    remindBeforeMinutes,
    enabled,
    acknowledgedOccurrenceMicros,
    createdAtMicros,
    updatedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.eventDateMicros == this.eventDateMicros &&
          other.isBirthday == this.isBirthday &&
          other.isAllDay == this.isAllDay &&
          other.recurYearly == this.recurYearly &&
          other.remindBeforeMinutes == this.remindBeforeMinutes &&
          other.enabled == this.enabled &&
          other.acknowledgedOccurrenceMicros ==
              this.acknowledgedOccurrenceMicros &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros);
}

class EventsCompanion extends UpdateCompanion<EventRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> description;
  final Value<int> eventDateMicros;
  final Value<bool> isBirthday;
  final Value<bool> isAllDay;
  final Value<bool> recurYearly;
  final Value<int> remindBeforeMinutes;
  final Value<bool> enabled;
  final Value<int?> acknowledgedOccurrenceMicros;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.eventDateMicros = const Value.absent(),
    this.isBirthday = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.recurYearly = const Value.absent(),
    this.remindBeforeMinutes = const Value.absent(),
    this.enabled = const Value.absent(),
    this.acknowledgedOccurrenceMicros = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
  });
  EventsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    required int eventDateMicros,
    this.isBirthday = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.recurYearly = const Value.absent(),
    this.remindBeforeMinutes = const Value.absent(),
    this.enabled = const Value.absent(),
    this.acknowledgedOccurrenceMicros = const Value.absent(),
    required int createdAtMicros,
    required int updatedAtMicros,
  }) : title = Value(title),
       eventDateMicros = Value(eventDateMicros),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<EventRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<int>? eventDateMicros,
    Expression<bool>? isBirthday,
    Expression<bool>? isAllDay,
    Expression<bool>? recurYearly,
    Expression<int>? remindBeforeMinutes,
    Expression<bool>? enabled,
    Expression<int>? acknowledgedOccurrenceMicros,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (eventDateMicros != null) 'event_date_micros': eventDateMicros,
      if (isBirthday != null) 'is_birthday': isBirthday,
      if (isAllDay != null) 'is_all_day': isAllDay,
      if (recurYearly != null) 'recur_yearly': recurYearly,
      if (remindBeforeMinutes != null)
        'remind_before_minutes': remindBeforeMinutes,
      if (enabled != null) 'enabled': enabled,
      if (acknowledgedOccurrenceMicros != null)
        'acknowledged_occurrence_micros': acknowledgedOccurrenceMicros,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
    });
  }

  EventsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? description,
    Value<int>? eventDateMicros,
    Value<bool>? isBirthday,
    Value<bool>? isAllDay,
    Value<bool>? recurYearly,
    Value<int>? remindBeforeMinutes,
    Value<bool>? enabled,
    Value<int?>? acknowledgedOccurrenceMicros,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      eventDateMicros: eventDateMicros ?? this.eventDateMicros,
      isBirthday: isBirthday ?? this.isBirthday,
      isAllDay: isAllDay ?? this.isAllDay,
      recurYearly: recurYearly ?? this.recurYearly,
      remindBeforeMinutes: remindBeforeMinutes ?? this.remindBeforeMinutes,
      enabled: enabled ?? this.enabled,
      acknowledgedOccurrenceMicros:
          acknowledgedOccurrenceMicros ?? this.acknowledgedOccurrenceMicros,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (eventDateMicros.present) {
      map['event_date_micros'] = Variable<int>(eventDateMicros.value);
    }
    if (isBirthday.present) {
      map['is_birthday'] = Variable<bool>(isBirthday.value);
    }
    if (isAllDay.present) {
      map['is_all_day'] = Variable<bool>(isAllDay.value);
    }
    if (recurYearly.present) {
      map['recur_yearly'] = Variable<bool>(recurYearly.value);
    }
    if (remindBeforeMinutes.present) {
      map['remind_before_minutes'] = Variable<int>(remindBeforeMinutes.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (acknowledgedOccurrenceMicros.present) {
      map['acknowledged_occurrence_micros'] = Variable<int>(
        acknowledgedOccurrenceMicros.value,
      );
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('eventDateMicros: $eventDateMicros, ')
          ..write('isBirthday: $isBirthday, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('recurYearly: $recurYearly, ')
          ..write('remindBeforeMinutes: $remindBeforeMinutes, ')
          ..write('enabled: $enabled, ')
          ..write(
            'acknowledgedOccurrenceMicros: $acknowledgedOccurrenceMicros, ',
          )
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros')
          ..write(')'))
        .toString();
  }
}

class $QuietAppsTable extends QuietApps
    with TableInfo<$QuietAppsTable, QuietAppRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuietAppsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMicrosMeta = const VerificationMeta(
    'addedAtMicros',
  );
  @override
  late final GeneratedColumn<int> addedAtMicros = GeneratedColumn<int>(
    'added_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageName,
    displayName,
    addedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiet_apps';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuietAppRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('added_at_micros')) {
      context.handle(
        _addedAtMicrosMeta,
        addedAtMicros.isAcceptableOrUnknown(
          data['added_at_micros']!,
          _addedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_addedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageName};
  @override
  QuietAppRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuietAppRow(
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      addedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at_micros'],
      )!,
    );
  }

  @override
  $QuietAppsTable createAlias(String alias) {
    return $QuietAppsTable(attachedDatabase, alias);
  }
}

class QuietAppRow extends DataClass implements Insertable<QuietAppRow> {
  final String packageName;
  final String displayName;
  final int addedAtMicros;
  const QuietAppRow({
    required this.packageName,
    required this.displayName,
    required this.addedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_name'] = Variable<String>(packageName);
    map['display_name'] = Variable<String>(displayName);
    map['added_at_micros'] = Variable<int>(addedAtMicros);
    return map;
  }

  QuietAppsCompanion toCompanion(bool nullToAbsent) {
    return QuietAppsCompanion(
      packageName: Value(packageName),
      displayName: Value(displayName),
      addedAtMicros: Value(addedAtMicros),
    );
  }

  factory QuietAppRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuietAppRow(
      packageName: serializer.fromJson<String>(json['packageName']),
      displayName: serializer.fromJson<String>(json['displayName']),
      addedAtMicros: serializer.fromJson<int>(json['addedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packageName': serializer.toJson<String>(packageName),
      'displayName': serializer.toJson<String>(displayName),
      'addedAtMicros': serializer.toJson<int>(addedAtMicros),
    };
  }

  QuietAppRow copyWith({
    String? packageName,
    String? displayName,
    int? addedAtMicros,
  }) => QuietAppRow(
    packageName: packageName ?? this.packageName,
    displayName: displayName ?? this.displayName,
    addedAtMicros: addedAtMicros ?? this.addedAtMicros,
  );
  QuietAppRow copyWithCompanion(QuietAppsCompanion data) {
    return QuietAppRow(
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      addedAtMicros: data.addedAtMicros.present
          ? data.addedAtMicros.value
          : this.addedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuietAppRow(')
          ..write('packageName: $packageName, ')
          ..write('displayName: $displayName, ')
          ..write('addedAtMicros: $addedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(packageName, displayName, addedAtMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuietAppRow &&
          other.packageName == this.packageName &&
          other.displayName == this.displayName &&
          other.addedAtMicros == this.addedAtMicros);
}

class QuietAppsCompanion extends UpdateCompanion<QuietAppRow> {
  final Value<String> packageName;
  final Value<String> displayName;
  final Value<int> addedAtMicros;
  final Value<int> rowid;
  const QuietAppsCompanion({
    this.packageName = const Value.absent(),
    this.displayName = const Value.absent(),
    this.addedAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuietAppsCompanion.insert({
    required String packageName,
    required String displayName,
    required int addedAtMicros,
    this.rowid = const Value.absent(),
  }) : packageName = Value(packageName),
       displayName = Value(displayName),
       addedAtMicros = Value(addedAtMicros);
  static Insertable<QuietAppRow> custom({
    Expression<String>? packageName,
    Expression<String>? displayName,
    Expression<int>? addedAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageName != null) 'package_name': packageName,
      if (displayName != null) 'display_name': displayName,
      if (addedAtMicros != null) 'added_at_micros': addedAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuietAppsCompanion copyWith({
    Value<String>? packageName,
    Value<String>? displayName,
    Value<int>? addedAtMicros,
    Value<int>? rowid,
  }) {
    return QuietAppsCompanion(
      packageName: packageName ?? this.packageName,
      displayName: displayName ?? this.displayName,
      addedAtMicros: addedAtMicros ?? this.addedAtMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (addedAtMicros.present) {
      map['added_at_micros'] = Variable<int>(addedAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuietAppsCompanion(')
          ..write('packageName: $packageName, ')
          ..write('displayName: $displayName, ')
          ..write('addedAtMicros: $addedAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$WijitDatabase extends GeneratedDatabase {
  _$WijitDatabase(QueryExecutor e) : super(e);
  $WijitDatabaseManager get managers => $WijitDatabaseManager(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $ReminderInstancesTable reminderInstances =
      $ReminderInstancesTable(this);
  late final $DeferredQueueTable deferredQueue = $DeferredQueueTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $TimersTable timers = $TimersTable(this);
  late final $MedsTable meds = $MedsTable(this);
  late final $MedDoseLogsTable medDoseLogs = $MedDoseLogsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $QuietAppsTable quietApps = $QuietAppsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    reminders,
    reminderInstances,
    deferredQueue,
    notes,
    timers,
    meds,
    medDoseLogs,
    events,
    quietApps,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reminders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminder_instances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('med_dose_logs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$RemindersTableCreateCompanionBuilder =
    RemindersCompanion Function({
      Value<int> id,
      required String title,
      Value<String> message,
      required String kind,
      required String priority,
      required String scheduleType,
      Value<int?> intervalMinutes,
      Value<int?> timeOfDayMinutes,
      Value<String> repeatDays,
      Value<int?> scheduledAtMicros,
      Value<bool> enabled,
      Value<String?> sourceType,
      Value<int?> sourceId,
      required int createdAtMicros,
      required int updatedAtMicros,
    });
typedef $$RemindersTableUpdateCompanionBuilder =
    RemindersCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> message,
      Value<String> kind,
      Value<String> priority,
      Value<String> scheduleType,
      Value<int?> intervalMinutes,
      Value<int?> timeOfDayMinutes,
      Value<String> repeatDays,
      Value<int?> scheduledAtMicros,
      Value<bool> enabled,
      Value<String?> sourceType,
      Value<int?> sourceId,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
    });

final class $$RemindersTableReferences
    extends BaseReferences<_$WijitDatabase, $RemindersTable, ReminderRow> {
  $$RemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ReminderInstancesTable, List<ReminderInstanceRow>>
  _reminderInstancesRefsTable(_$WijitDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reminderInstances,
        aliasName: 'reminders__id__reminder_instances__reminder_id',
      );

  $$ReminderInstancesTableProcessedTableManager get reminderInstancesRefs {
    final manager = $$ReminderInstancesTableTableManager(
      $_db,
      $_db.reminderInstances,
    ).filter((f) => f.reminderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderInstancesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RemindersTableFilterComposer
    extends Composer<_$WijitDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeOfDayMinutes => $composableBuilder(
    column: $table.timeOfDayMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledAtMicros => $composableBuilder(
    column: $table.scheduledAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> reminderInstancesRefs(
    Expression<bool> Function($$ReminderInstancesTableFilterComposer f) f,
  ) {
    final $$ReminderInstancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderInstances,
      getReferencedColumn: (t) => t.reminderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderInstancesTableFilterComposer(
            $db: $db,
            $table: $db.reminderInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RemindersTableOrderingComposer
    extends Composer<_$WijitDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeOfDayMinutes => $composableBuilder(
    column: $table.timeOfDayMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledAtMicros => $composableBuilder(
    column: $table.scheduledAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$WijitDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timeOfDayMinutes => $composableBuilder(
    column: $table.timeOfDayMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledAtMicros => $composableBuilder(
    column: $table.scheduledAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  Expression<T> reminderInstancesRefs<T extends Object>(
    Expression<T> Function($$ReminderInstancesTableAnnotationComposer a) f,
  ) {
    final $$ReminderInstancesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderInstances,
          getReferencedColumn: (t) => t.reminderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderInstancesTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderInstances,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $RemindersTable,
          ReminderRow,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (ReminderRow, $$RemindersTableReferences),
          ReminderRow,
          PrefetchHooks Function({bool reminderInstancesRefs})
        > {
  $$RemindersTableTableManager(_$WijitDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> scheduleType = const Value.absent(),
                Value<int?> intervalMinutes = const Value.absent(),
                Value<int?> timeOfDayMinutes = const Value.absent(),
                Value<String> repeatDays = const Value.absent(),
                Value<int?> scheduledAtMicros = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> sourceType = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                title: title,
                message: message,
                kind: kind,
                priority: priority,
                scheduleType: scheduleType,
                intervalMinutes: intervalMinutes,
                timeOfDayMinutes: timeOfDayMinutes,
                repeatDays: repeatDays,
                scheduledAtMicros: scheduledAtMicros,
                enabled: enabled,
                sourceType: sourceType,
                sourceId: sourceId,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String> message = const Value.absent(),
                required String kind,
                required String priority,
                required String scheduleType,
                Value<int?> intervalMinutes = const Value.absent(),
                Value<int?> timeOfDayMinutes = const Value.absent(),
                Value<String> repeatDays = const Value.absent(),
                Value<int?> scheduledAtMicros = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> sourceType = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                required int createdAtMicros,
                required int updatedAtMicros,
              }) => RemindersCompanion.insert(
                id: id,
                title: title,
                message: message,
                kind: kind,
                priority: priority,
                scheduleType: scheduleType,
                intervalMinutes: intervalMinutes,
                timeOfDayMinutes: timeOfDayMinutes,
                repeatDays: repeatDays,
                scheduledAtMicros: scheduledAtMicros,
                enabled: enabled,
                sourceType: sourceType,
                sourceId: sourceId,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, ReminderRow>(table),
                  $$RemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reminderInstancesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (reminderInstancesRefs) db.reminderInstances,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reminderInstancesRefs)
                    await $_getPrefetchedDataByColumns<
                      ReminderRow,
                      $RemindersTable,
                      ReminderInstanceRow,
                      $ReminderInstancesTable
                    >(
                      currentTable: table,
                      referencedTable: $$RemindersTableReferences
                          ._reminderInstancesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RemindersTableReferences(
                            db,
                            table,
                            p0,
                          ).reminderInstancesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'reminder_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $RemindersTable,
      ReminderRow,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (ReminderRow, $$RemindersTableReferences),
      ReminderRow,
      PrefetchHooks Function({bool reminderInstancesRefs})
    >;
typedef $$ReminderInstancesTableCreateCompanionBuilder =
    ReminderInstancesCompanion Function({
      Value<int> id,
      required int reminderId,
      required int scheduledForMicros,
      required String status,
      Value<int?> snoozedUntilMicros,
      Value<int?> actedAtMicros,
      required int updatedAtMicros,
    });
typedef $$ReminderInstancesTableUpdateCompanionBuilder =
    ReminderInstancesCompanion Function({
      Value<int> id,
      Value<int> reminderId,
      Value<int> scheduledForMicros,
      Value<String> status,
      Value<int?> snoozedUntilMicros,
      Value<int?> actedAtMicros,
      Value<int> updatedAtMicros,
    });

final class $$ReminderInstancesTableReferences
    extends
        BaseReferences<
          _$WijitDatabase,
          $ReminderInstancesTable,
          ReminderInstanceRow
        > {
  $$ReminderInstancesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RemindersTable _reminderIdTable(_$WijitDatabase db) => db.reminders
      .createAlias('reminder_instances__reminder_id__reminders__id');

  $$RemindersTableProcessedTableManager get reminderId {
    final $_column = $_itemColumn<int>('reminder_id')!;

    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reminderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReminderInstancesTableFilterComposer
    extends Composer<_$WijitDatabase, $ReminderInstancesTable> {
  $$ReminderInstancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledForMicros => $composableBuilder(
    column: $table.scheduledForMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozedUntilMicros => $composableBuilder(
    column: $table.snoozedUntilMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actedAtMicros => $composableBuilder(
    column: $table.actedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  $$RemindersTableFilterComposer get reminderId {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderInstancesTableOrderingComposer
    extends Composer<_$WijitDatabase, $ReminderInstancesTable> {
  $$ReminderInstancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledForMicros => $composableBuilder(
    column: $table.scheduledForMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozedUntilMicros => $composableBuilder(
    column: $table.snoozedUntilMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actedAtMicros => $composableBuilder(
    column: $table.actedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  $$RemindersTableOrderingComposer get reminderId {
    final $$RemindersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableOrderingComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderInstancesTableAnnotationComposer
    extends Composer<_$WijitDatabase, $ReminderInstancesTable> {
  $$ReminderInstancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get scheduledForMicros => $composableBuilder(
    column: $table.scheduledForMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get snoozedUntilMicros => $composableBuilder(
    column: $table.snoozedUntilMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actedAtMicros => $composableBuilder(
    column: $table.actedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  $$RemindersTableAnnotationComposer get reminderId {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderInstancesTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $ReminderInstancesTable,
          ReminderInstanceRow,
          $$ReminderInstancesTableFilterComposer,
          $$ReminderInstancesTableOrderingComposer,
          $$ReminderInstancesTableAnnotationComposer,
          $$ReminderInstancesTableCreateCompanionBuilder,
          $$ReminderInstancesTableUpdateCompanionBuilder,
          (ReminderInstanceRow, $$ReminderInstancesTableReferences),
          ReminderInstanceRow,
          PrefetchHooks Function({bool reminderId})
        > {
  $$ReminderInstancesTableTableManager(
    _$WijitDatabase db,
    $ReminderInstancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderInstancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderInstancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderInstancesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> reminderId = const Value.absent(),
                Value<int> scheduledForMicros = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> snoozedUntilMicros = const Value.absent(),
                Value<int?> actedAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
              }) => ReminderInstancesCompanion(
                id: id,
                reminderId: reminderId,
                scheduledForMicros: scheduledForMicros,
                status: status,
                snoozedUntilMicros: snoozedUntilMicros,
                actedAtMicros: actedAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int reminderId,
                required int scheduledForMicros,
                required String status,
                Value<int?> snoozedUntilMicros = const Value.absent(),
                Value<int?> actedAtMicros = const Value.absent(),
                required int updatedAtMicros,
              }) => ReminderInstancesCompanion.insert(
                id: id,
                reminderId: reminderId,
                scheduledForMicros: scheduledForMicros,
                status: status,
                snoozedUntilMicros: snoozedUntilMicros,
                actedAtMicros: actedAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderInstancesTable, ReminderInstanceRow>(
                    table,
                  ),
                  $$ReminderInstancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reminderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (reminderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.reminderId,
                                referencedTable:
                                    $$ReminderInstancesTableReferences
                                        ._reminderIdTable(db),
                                referencedColumn:
                                    $$ReminderInstancesTableReferences
                                        ._reminderIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReminderInstancesTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $ReminderInstancesTable,
      ReminderInstanceRow,
      $$ReminderInstancesTableFilterComposer,
      $$ReminderInstancesTableOrderingComposer,
      $$ReminderInstancesTableAnnotationComposer,
      $$ReminderInstancesTableCreateCompanionBuilder,
      $$ReminderInstancesTableUpdateCompanionBuilder,
      (ReminderInstanceRow, $$ReminderInstancesTableReferences),
      ReminderInstanceRow,
      PrefetchHooks Function({bool reminderId})
    >;
typedef $$DeferredQueueTableCreateCompanionBuilder =
    DeferredQueueCompanion Function({
      Value<int> id,
      required int reminderId,
      Value<int?> instanceId,
      required String title,
      Value<String> message,
      required String reason,
      required String status,
      required int queuedAtMicros,
      Value<int?> expiresAtMicros,
      Value<int?> resurfacedAtMicros,
    });
typedef $$DeferredQueueTableUpdateCompanionBuilder =
    DeferredQueueCompanion Function({
      Value<int> id,
      Value<int> reminderId,
      Value<int?> instanceId,
      Value<String> title,
      Value<String> message,
      Value<String> reason,
      Value<String> status,
      Value<int> queuedAtMicros,
      Value<int?> expiresAtMicros,
      Value<int?> resurfacedAtMicros,
    });

class $$DeferredQueueTableFilterComposer
    extends Composer<_$WijitDatabase, $DeferredQueueTable> {
  $$DeferredQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderId => $composableBuilder(
    column: $table.reminderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get instanceId => $composableBuilder(
    column: $table.instanceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get queuedAtMicros => $composableBuilder(
    column: $table.queuedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAtMicros => $composableBuilder(
    column: $table.expiresAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resurfacedAtMicros => $composableBuilder(
    column: $table.resurfacedAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeferredQueueTableOrderingComposer
    extends Composer<_$WijitDatabase, $DeferredQueueTable> {
  $$DeferredQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderId => $composableBuilder(
    column: $table.reminderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get instanceId => $composableBuilder(
    column: $table.instanceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queuedAtMicros => $composableBuilder(
    column: $table.queuedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAtMicros => $composableBuilder(
    column: $table.expiresAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resurfacedAtMicros => $composableBuilder(
    column: $table.resurfacedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeferredQueueTableAnnotationComposer
    extends Composer<_$WijitDatabase, $DeferredQueueTable> {
  $$DeferredQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get reminderId => $composableBuilder(
    column: $table.reminderId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get instanceId => $composableBuilder(
    column: $table.instanceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get queuedAtMicros => $composableBuilder(
    column: $table.queuedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expiresAtMicros => $composableBuilder(
    column: $table.expiresAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resurfacedAtMicros => $composableBuilder(
    column: $table.resurfacedAtMicros,
    builder: (column) => column,
  );
}

class $$DeferredQueueTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $DeferredQueueTable,
          DeferredQueueRow,
          $$DeferredQueueTableFilterComposer,
          $$DeferredQueueTableOrderingComposer,
          $$DeferredQueueTableAnnotationComposer,
          $$DeferredQueueTableCreateCompanionBuilder,
          $$DeferredQueueTableUpdateCompanionBuilder,
          (
            DeferredQueueRow,
            BaseReferences<
              _$WijitDatabase,
              $DeferredQueueTable,
              DeferredQueueRow
            >,
          ),
          DeferredQueueRow,
          PrefetchHooks Function()
        > {
  $$DeferredQueueTableTableManager(
    _$WijitDatabase db,
    $DeferredQueueTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeferredQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeferredQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeferredQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> reminderId = const Value.absent(),
                Value<int?> instanceId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> queuedAtMicros = const Value.absent(),
                Value<int?> expiresAtMicros = const Value.absent(),
                Value<int?> resurfacedAtMicros = const Value.absent(),
              }) => DeferredQueueCompanion(
                id: id,
                reminderId: reminderId,
                instanceId: instanceId,
                title: title,
                message: message,
                reason: reason,
                status: status,
                queuedAtMicros: queuedAtMicros,
                expiresAtMicros: expiresAtMicros,
                resurfacedAtMicros: resurfacedAtMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int reminderId,
                Value<int?> instanceId = const Value.absent(),
                required String title,
                Value<String> message = const Value.absent(),
                required String reason,
                required String status,
                required int queuedAtMicros,
                Value<int?> expiresAtMicros = const Value.absent(),
                Value<int?> resurfacedAtMicros = const Value.absent(),
              }) => DeferredQueueCompanion.insert(
                id: id,
                reminderId: reminderId,
                instanceId: instanceId,
                title: title,
                message: message,
                reason: reason,
                status: status,
                queuedAtMicros: queuedAtMicros,
                expiresAtMicros: expiresAtMicros,
                resurfacedAtMicros: resurfacedAtMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeferredQueueTable, DeferredQueueRow>(table),
                  BaseReferences<
                    _$WijitDatabase,
                    $DeferredQueueTable,
                    DeferredQueueRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeferredQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $DeferredQueueTable,
      DeferredQueueRow,
      $$DeferredQueueTableFilterComposer,
      $$DeferredQueueTableOrderingComposer,
      $$DeferredQueueTableAnnotationComposer,
      $$DeferredQueueTableCreateCompanionBuilder,
      $$DeferredQueueTableUpdateCompanionBuilder,
      (
        DeferredQueueRow,
        BaseReferences<_$WijitDatabase, $DeferredQueueTable, DeferredQueueRow>,
      ),
      DeferredQueueRow,
      PrefetchHooks Function()
    >;
typedef $$NotesTableCreateCompanionBuilder =
    NotesCompanion Function({
      Value<int> id,
      required String title,
      Value<String> content,
      Value<bool> isPinned,
      required int createdAtMicros,
      required int updatedAtMicros,
    });
typedef $$NotesTableUpdateCompanionBuilder =
    NotesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> content,
      Value<bool> isPinned,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
    });

class $$NotesTableFilterComposer
    extends Composer<_$WijitDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$WijitDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$WijitDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $NotesTable,
          NoteRow,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (NoteRow, BaseReferences<_$WijitDatabase, $NotesTable, NoteRow>),
          NoteRow,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$WijitDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                title: title,
                content: content,
                isPinned: isPinned,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String> content = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                required int createdAtMicros,
                required int updatedAtMicros,
              }) => NotesCompanion.insert(
                id: id,
                title: title,
                content: content,
                isPinned: isPinned,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, NoteRow>(table),
                  BaseReferences<_$WijitDatabase, $NotesTable, NoteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $NotesTable,
      NoteRow,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (NoteRow, BaseReferences<_$WijitDatabase, $NotesTable, NoteRow>),
      NoteRow,
      PrefetchHooks Function()
    >;
typedef $$TimersTableCreateCompanionBuilder =
    TimersCompanion Function({
      Value<int> id,
      required String label,
      required int durationSeconds,
      required int remainingSeconds,
      required String status,
      Value<int?> startedAtMicros,
      Value<int?> endsAtMicros,
      required int createdAtMicros,
      required int updatedAtMicros,
    });
typedef $$TimersTableUpdateCompanionBuilder =
    TimersCompanion Function({
      Value<int> id,
      Value<String> label,
      Value<int> durationSeconds,
      Value<int> remainingSeconds,
      Value<String> status,
      Value<int?> startedAtMicros,
      Value<int?> endsAtMicros,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
    });

class $$TimersTableFilterComposer
    extends Composer<_$WijitDatabase, $TimersTable> {
  $$TimersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remainingSeconds => $composableBuilder(
    column: $table.remainingSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMicros => $composableBuilder(
    column: $table.startedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endsAtMicros => $composableBuilder(
    column: $table.endsAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TimersTableOrderingComposer
    extends Composer<_$WijitDatabase, $TimersTable> {
  $$TimersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remainingSeconds => $composableBuilder(
    column: $table.remainingSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMicros => $composableBuilder(
    column: $table.startedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endsAtMicros => $composableBuilder(
    column: $table.endsAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TimersTableAnnotationComposer
    extends Composer<_$WijitDatabase, $TimersTable> {
  $$TimersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remainingSeconds => $composableBuilder(
    column: $table.remainingSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get startedAtMicros => $composableBuilder(
    column: $table.startedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endsAtMicros => $composableBuilder(
    column: $table.endsAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );
}

class $$TimersTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $TimersTable,
          TimerRow,
          $$TimersTableFilterComposer,
          $$TimersTableOrderingComposer,
          $$TimersTableAnnotationComposer,
          $$TimersTableCreateCompanionBuilder,
          $$TimersTableUpdateCompanionBuilder,
          (TimerRow, BaseReferences<_$WijitDatabase, $TimersTable, TimerRow>),
          TimerRow,
          PrefetchHooks Function()
        > {
  $$TimersTableTableManager(_$WijitDatabase db, $TimersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<int> remainingSeconds = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> startedAtMicros = const Value.absent(),
                Value<int?> endsAtMicros = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
              }) => TimersCompanion(
                id: id,
                label: label,
                durationSeconds: durationSeconds,
                remainingSeconds: remainingSeconds,
                status: status,
                startedAtMicros: startedAtMicros,
                endsAtMicros: endsAtMicros,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String label,
                required int durationSeconds,
                required int remainingSeconds,
                required String status,
                Value<int?> startedAtMicros = const Value.absent(),
                Value<int?> endsAtMicros = const Value.absent(),
                required int createdAtMicros,
                required int updatedAtMicros,
              }) => TimersCompanion.insert(
                id: id,
                label: label,
                durationSeconds: durationSeconds,
                remainingSeconds: remainingSeconds,
                status: status,
                startedAtMicros: startedAtMicros,
                endsAtMicros: endsAtMicros,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimersTable, TimerRow>(table),
                  BaseReferences<_$WijitDatabase, $TimersTable, TimerRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TimersTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $TimersTable,
      TimerRow,
      $$TimersTableFilterComposer,
      $$TimersTableOrderingComposer,
      $$TimersTableAnnotationComposer,
      $$TimersTableCreateCompanionBuilder,
      $$TimersTableUpdateCompanionBuilder,
      (TimerRow, BaseReferences<_$WijitDatabase, $TimersTable, TimerRow>),
      TimerRow,
      PrefetchHooks Function()
    >;
typedef $$MedsTableCreateCompanionBuilder =
    MedsCompanion Function({
      Value<int> id,
      required String name,
      required String dosage,
      Value<String> notes,
      required String scheduleMinutesOfDay,
      Value<String> repeatDays,
      Value<bool> enabled,
      Value<int?> lastTakenAtMicros,
      required int createdAtMicros,
      required int updatedAtMicros,
    });
typedef $$MedsTableUpdateCompanionBuilder =
    MedsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> dosage,
      Value<String> notes,
      Value<String> scheduleMinutesOfDay,
      Value<String> repeatDays,
      Value<bool> enabled,
      Value<int?> lastTakenAtMicros,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
    });

final class $$MedsTableReferences
    extends BaseReferences<_$WijitDatabase, $MedsTable, MedRow> {
  $$MedsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MedDoseLogsTable, List<MedDoseLogRow>>
  _medDoseLogsRefsTable(_$WijitDatabase db) => MultiTypedResultKey.fromTable(
    db.medDoseLogs,
    aliasName: 'meds__id__med_dose_logs__med_id',
  );

  $$MedDoseLogsTableProcessedTableManager get medDoseLogsRefs {
    final manager = $$MedDoseLogsTableTableManager(
      $_db,
      $_db.medDoseLogs,
    ).filter((f) => f.medId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_medDoseLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedsTableFilterComposer extends Composer<_$WijitDatabase, $MedsTable> {
  $$MedsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosage => $composableBuilder(
    column: $table.dosage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleMinutesOfDay => $composableBuilder(
    column: $table.scheduleMinutesOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastTakenAtMicros => $composableBuilder(
    column: $table.lastTakenAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> medDoseLogsRefs(
    Expression<bool> Function($$MedDoseLogsTableFilterComposer f) f,
  ) {
    final $$MedDoseLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medDoseLogs,
      getReferencedColumn: (t) => t.medId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedDoseLogsTableFilterComposer(
            $db: $db,
            $table: $db.medDoseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedsTableOrderingComposer
    extends Composer<_$WijitDatabase, $MedsTable> {
  $$MedsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosage => $composableBuilder(
    column: $table.dosage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleMinutesOfDay => $composableBuilder(
    column: $table.scheduleMinutesOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastTakenAtMicros => $composableBuilder(
    column: $table.lastTakenAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedsTableAnnotationComposer
    extends Composer<_$WijitDatabase, $MedsTable> {
  $$MedsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dosage =>
      $composableBuilder(column: $table.dosage, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get scheduleMinutesOfDay => $composableBuilder(
    column: $table.scheduleMinutesOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get lastTakenAtMicros => $composableBuilder(
    column: $table.lastTakenAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  Expression<T> medDoseLogsRefs<T extends Object>(
    Expression<T> Function($$MedDoseLogsTableAnnotationComposer a) f,
  ) {
    final $$MedDoseLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medDoseLogs,
      getReferencedColumn: (t) => t.medId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedDoseLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.medDoseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedsTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $MedsTable,
          MedRow,
          $$MedsTableFilterComposer,
          $$MedsTableOrderingComposer,
          $$MedsTableAnnotationComposer,
          $$MedsTableCreateCompanionBuilder,
          $$MedsTableUpdateCompanionBuilder,
          (MedRow, $$MedsTableReferences),
          MedRow,
          PrefetchHooks Function({bool medDoseLogsRefs})
        > {
  $$MedsTableTableManager(_$WijitDatabase db, $MedsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> dosage = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> scheduleMinutesOfDay = const Value.absent(),
                Value<String> repeatDays = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> lastTakenAtMicros = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
              }) => MedsCompanion(
                id: id,
                name: name,
                dosage: dosage,
                notes: notes,
                scheduleMinutesOfDay: scheduleMinutesOfDay,
                repeatDays: repeatDays,
                enabled: enabled,
                lastTakenAtMicros: lastTakenAtMicros,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String dosage,
                Value<String> notes = const Value.absent(),
                required String scheduleMinutesOfDay,
                Value<String> repeatDays = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> lastTakenAtMicros = const Value.absent(),
                required int createdAtMicros,
                required int updatedAtMicros,
              }) => MedsCompanion.insert(
                id: id,
                name: name,
                dosage: dosage,
                notes: notes,
                scheduleMinutesOfDay: scheduleMinutesOfDay,
                repeatDays: repeatDays,
                enabled: enabled,
                lastTakenAtMicros: lastTakenAtMicros,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedsTable, MedRow>(table),
                  $$MedsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({medDoseLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (medDoseLogsRefs) db.medDoseLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (medDoseLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      MedRow,
                      $MedsTable,
                      MedDoseLogRow,
                      $MedDoseLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$MedsTableReferences
                          ._medDoseLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MedsTableReferences(db, table, p0).medDoseLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'med_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MedsTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $MedsTable,
      MedRow,
      $$MedsTableFilterComposer,
      $$MedsTableOrderingComposer,
      $$MedsTableAnnotationComposer,
      $$MedsTableCreateCompanionBuilder,
      $$MedsTableUpdateCompanionBuilder,
      (MedRow, $$MedsTableReferences),
      MedRow,
      PrefetchHooks Function({bool medDoseLogsRefs})
    >;
typedef $$MedDoseLogsTableCreateCompanionBuilder =
    MedDoseLogsCompanion Function({
      Value<int> id,
      required int medId,
      required int doseIndex,
      required int scheduledForMicros,
      required int takenAtMicros,
    });
typedef $$MedDoseLogsTableUpdateCompanionBuilder =
    MedDoseLogsCompanion Function({
      Value<int> id,
      Value<int> medId,
      Value<int> doseIndex,
      Value<int> scheduledForMicros,
      Value<int> takenAtMicros,
    });

final class $$MedDoseLogsTableReferences
    extends BaseReferences<_$WijitDatabase, $MedDoseLogsTable, MedDoseLogRow> {
  $$MedDoseLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MedsTable _medIdTable(_$WijitDatabase db) =>
      db.meds.createAlias('med_dose_logs__med_id__meds__id');

  $$MedsTableProcessedTableManager get medId {
    final $_column = $_itemColumn<int>('med_id')!;

    final manager = $$MedsTableTableManager(
      $_db,
      $_db.meds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MedDoseLogsTableFilterComposer
    extends Composer<_$WijitDatabase, $MedDoseLogsTable> {
  $$MedDoseLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get doseIndex => $composableBuilder(
    column: $table.doseIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledForMicros => $composableBuilder(
    column: $table.scheduledForMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get takenAtMicros => $composableBuilder(
    column: $table.takenAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  $$MedsTableFilterComposer get medId {
    final $$MedsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medId,
      referencedTable: $db.meds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedsTableFilterComposer(
            $db: $db,
            $table: $db.meds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedDoseLogsTableOrderingComposer
    extends Composer<_$WijitDatabase, $MedDoseLogsTable> {
  $$MedDoseLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get doseIndex => $composableBuilder(
    column: $table.doseIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledForMicros => $composableBuilder(
    column: $table.scheduledForMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenAtMicros => $composableBuilder(
    column: $table.takenAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedsTableOrderingComposer get medId {
    final $$MedsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medId,
      referencedTable: $db.meds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedsTableOrderingComposer(
            $db: $db,
            $table: $db.meds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedDoseLogsTableAnnotationComposer
    extends Composer<_$WijitDatabase, $MedDoseLogsTable> {
  $$MedDoseLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get doseIndex =>
      $composableBuilder(column: $table.doseIndex, builder: (column) => column);

  GeneratedColumn<int> get scheduledForMicros => $composableBuilder(
    column: $table.scheduledForMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get takenAtMicros => $composableBuilder(
    column: $table.takenAtMicros,
    builder: (column) => column,
  );

  $$MedsTableAnnotationComposer get medId {
    final $$MedsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medId,
      referencedTable: $db.meds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedsTableAnnotationComposer(
            $db: $db,
            $table: $db.meds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedDoseLogsTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $MedDoseLogsTable,
          MedDoseLogRow,
          $$MedDoseLogsTableFilterComposer,
          $$MedDoseLogsTableOrderingComposer,
          $$MedDoseLogsTableAnnotationComposer,
          $$MedDoseLogsTableCreateCompanionBuilder,
          $$MedDoseLogsTableUpdateCompanionBuilder,
          (MedDoseLogRow, $$MedDoseLogsTableReferences),
          MedDoseLogRow,
          PrefetchHooks Function({bool medId})
        > {
  $$MedDoseLogsTableTableManager(_$WijitDatabase db, $MedDoseLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedDoseLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedDoseLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedDoseLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> medId = const Value.absent(),
                Value<int> doseIndex = const Value.absent(),
                Value<int> scheduledForMicros = const Value.absent(),
                Value<int> takenAtMicros = const Value.absent(),
              }) => MedDoseLogsCompanion(
                id: id,
                medId: medId,
                doseIndex: doseIndex,
                scheduledForMicros: scheduledForMicros,
                takenAtMicros: takenAtMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int medId,
                required int doseIndex,
                required int scheduledForMicros,
                required int takenAtMicros,
              }) => MedDoseLogsCompanion.insert(
                id: id,
                medId: medId,
                doseIndex: doseIndex,
                scheduledForMicros: scheduledForMicros,
                takenAtMicros: takenAtMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedDoseLogsTable, MedDoseLogRow>(table),
                  $$MedDoseLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({medId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (medId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.medId,
                                referencedTable: $$MedDoseLogsTableReferences
                                    ._medIdTable(db),
                                referencedColumn: $$MedDoseLogsTableReferences
                                    ._medIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MedDoseLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $MedDoseLogsTable,
      MedDoseLogRow,
      $$MedDoseLogsTableFilterComposer,
      $$MedDoseLogsTableOrderingComposer,
      $$MedDoseLogsTableAnnotationComposer,
      $$MedDoseLogsTableCreateCompanionBuilder,
      $$MedDoseLogsTableUpdateCompanionBuilder,
      (MedDoseLogRow, $$MedDoseLogsTableReferences),
      MedDoseLogRow,
      PrefetchHooks Function({bool medId})
    >;
typedef $$EventsTableCreateCompanionBuilder =
    EventsCompanion Function({
      Value<int> id,
      required String title,
      Value<String> description,
      required int eventDateMicros,
      Value<bool> isBirthday,
      Value<bool> isAllDay,
      Value<bool> recurYearly,
      Value<int> remindBeforeMinutes,
      Value<bool> enabled,
      Value<int?> acknowledgedOccurrenceMicros,
      required int createdAtMicros,
      required int updatedAtMicros,
    });
typedef $$EventsTableUpdateCompanionBuilder =
    EventsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> description,
      Value<int> eventDateMicros,
      Value<bool> isBirthday,
      Value<bool> isAllDay,
      Value<bool> recurYearly,
      Value<int> remindBeforeMinutes,
      Value<bool> enabled,
      Value<int?> acknowledgedOccurrenceMicros,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
    });

class $$EventsTableFilterComposer
    extends Composer<_$WijitDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eventDateMicros => $composableBuilder(
    column: $table.eventDateMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBirthday => $composableBuilder(
    column: $table.isBirthday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get recurYearly => $composableBuilder(
    column: $table.recurYearly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindBeforeMinutes => $composableBuilder(
    column: $table.remindBeforeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acknowledgedOccurrenceMicros => $composableBuilder(
    column: $table.acknowledgedOccurrenceMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventsTableOrderingComposer
    extends Composer<_$WijitDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eventDateMicros => $composableBuilder(
    column: $table.eventDateMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBirthday => $composableBuilder(
    column: $table.isBirthday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get recurYearly => $composableBuilder(
    column: $table.recurYearly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindBeforeMinutes => $composableBuilder(
    column: $table.remindBeforeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acknowledgedOccurrenceMicros => $composableBuilder(
    column: $table.acknowledgedOccurrenceMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventsTableAnnotationComposer
    extends Composer<_$WijitDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eventDateMicros => $composableBuilder(
    column: $table.eventDateMicros,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBirthday => $composableBuilder(
    column: $table.isBirthday,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAllDay =>
      $composableBuilder(column: $table.isAllDay, builder: (column) => column);

  GeneratedColumn<bool> get recurYearly => $composableBuilder(
    column: $table.recurYearly,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindBeforeMinutes => $composableBuilder(
    column: $table.remindBeforeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get acknowledgedOccurrenceMicros => $composableBuilder(
    column: $table.acknowledgedOccurrenceMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $EventsTable,
          EventRow,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (EventRow, BaseReferences<_$WijitDatabase, $EventsTable, EventRow>),
          EventRow,
          PrefetchHooks Function()
        > {
  $$EventsTableTableManager(_$WijitDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> eventDateMicros = const Value.absent(),
                Value<bool> isBirthday = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<bool> recurYearly = const Value.absent(),
                Value<int> remindBeforeMinutes = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> acknowledgedOccurrenceMicros = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                title: title,
                description: description,
                eventDateMicros: eventDateMicros,
                isBirthday: isBirthday,
                isAllDay: isAllDay,
                recurYearly: recurYearly,
                remindBeforeMinutes: remindBeforeMinutes,
                enabled: enabled,
                acknowledgedOccurrenceMicros: acknowledgedOccurrenceMicros,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String> description = const Value.absent(),
                required int eventDateMicros,
                Value<bool> isBirthday = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<bool> recurYearly = const Value.absent(),
                Value<int> remindBeforeMinutes = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> acknowledgedOccurrenceMicros = const Value.absent(),
                required int createdAtMicros,
                required int updatedAtMicros,
              }) => EventsCompanion.insert(
                id: id,
                title: title,
                description: description,
                eventDateMicros: eventDateMicros,
                isBirthday: isBirthday,
                isAllDay: isAllDay,
                recurYearly: recurYearly,
                remindBeforeMinutes: remindBeforeMinutes,
                enabled: enabled,
                acknowledgedOccurrenceMicros: acknowledgedOccurrenceMicros,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, EventRow>(table),
                  BaseReferences<_$WijitDatabase, $EventsTable, EventRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $EventsTable,
      EventRow,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (EventRow, BaseReferences<_$WijitDatabase, $EventsTable, EventRow>),
      EventRow,
      PrefetchHooks Function()
    >;
typedef $$QuietAppsTableCreateCompanionBuilder =
    QuietAppsCompanion Function({
      required String packageName,
      required String displayName,
      required int addedAtMicros,
      Value<int> rowid,
    });
typedef $$QuietAppsTableUpdateCompanionBuilder =
    QuietAppsCompanion Function({
      Value<String> packageName,
      Value<String> displayName,
      Value<int> addedAtMicros,
      Value<int> rowid,
    });

class $$QuietAppsTableFilterComposer
    extends Composer<_$WijitDatabase, $QuietAppsTable> {
  $$QuietAppsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAtMicros => $composableBuilder(
    column: $table.addedAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuietAppsTableOrderingComposer
    extends Composer<_$WijitDatabase, $QuietAppsTable> {
  $$QuietAppsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAtMicros => $composableBuilder(
    column: $table.addedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuietAppsTableAnnotationComposer
    extends Composer<_$WijitDatabase, $QuietAppsTable> {
  $$QuietAppsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get addedAtMicros => $composableBuilder(
    column: $table.addedAtMicros,
    builder: (column) => column,
  );
}

class $$QuietAppsTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $QuietAppsTable,
          QuietAppRow,
          $$QuietAppsTableFilterComposer,
          $$QuietAppsTableOrderingComposer,
          $$QuietAppsTableAnnotationComposer,
          $$QuietAppsTableCreateCompanionBuilder,
          $$QuietAppsTableUpdateCompanionBuilder,
          (
            QuietAppRow,
            BaseReferences<_$WijitDatabase, $QuietAppsTable, QuietAppRow>,
          ),
          QuietAppRow,
          PrefetchHooks Function()
        > {
  $$QuietAppsTableTableManager(_$WijitDatabase db, $QuietAppsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuietAppsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuietAppsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuietAppsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageName = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> addedAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuietAppsCompanion(
                packageName: packageName,
                displayName: displayName,
                addedAtMicros: addedAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageName,
                required String displayName,
                required int addedAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => QuietAppsCompanion.insert(
                packageName: packageName,
                displayName: displayName,
                addedAtMicros: addedAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuietAppsTable, QuietAppRow>(table),
                  BaseReferences<_$WijitDatabase, $QuietAppsTable, QuietAppRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuietAppsTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $QuietAppsTable,
      QuietAppRow,
      $$QuietAppsTableFilterComposer,
      $$QuietAppsTableOrderingComposer,
      $$QuietAppsTableAnnotationComposer,
      $$QuietAppsTableCreateCompanionBuilder,
      $$QuietAppsTableUpdateCompanionBuilder,
      (
        QuietAppRow,
        BaseReferences<_$WijitDatabase, $QuietAppsTable, QuietAppRow>,
      ),
      QuietAppRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$WijitDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$WijitDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$WijitDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$WijitDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$WijitDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$WijitDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$WijitDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$WijitDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$WijitDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;

class $WijitDatabaseManager {
  final _$WijitDatabase _db;
  $WijitDatabaseManager(this._db);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$ReminderInstancesTableTableManager get reminderInstances =>
      $$ReminderInstancesTableTableManager(_db, _db.reminderInstances);
  $$DeferredQueueTableTableManager get deferredQueue =>
      $$DeferredQueueTableTableManager(_db, _db.deferredQueue);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$TimersTableTableManager get timers =>
      $$TimersTableTableManager(_db, _db.timers);
  $$MedsTableTableManager get meds => $$MedsTableTableManager(_db, _db.meds);
  $$MedDoseLogsTableTableManager get medDoseLogs =>
      $$MedDoseLogsTableTableManager(_db, _db.medDoseLogs);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$QuietAppsTableTableManager get quietApps =>
      $$QuietAppsTableTableManager(_db, _db.quietApps);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
