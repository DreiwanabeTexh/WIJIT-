import 'package:drift/drift.dart';

@DataClassName('ReminderRow')
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get message => text().withDefault(const Constant(''))();
  TextColumn get kind => text()();
  TextColumn get priority => text()();
  TextColumn get scheduleType => text()();
  IntColumn get intervalMinutes => integer().nullable()();
  IntColumn get timeOfDayMinutes => integer().nullable()();
  TextColumn get repeatDays => text().withDefault(const Constant(''))();
  IntColumn get scheduledAtMicros => integer().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get sourceType => text().nullable()();
  IntColumn get sourceId => integer().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
}

@DataClassName('ReminderInstanceRow')
class ReminderInstances extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get reminderId =>
      integer().references(Reminders, #id, onDelete: KeyAction.cascade)();
  IntColumn get scheduledForMicros => integer()();
  TextColumn get status => text()();
  IntColumn get snoozedUntilMicros => integer().nullable()();
  IntColumn get actedAtMicros => integer().nullable()();
  IntColumn get updatedAtMicros => integer()();
}

@DataClassName('DeferredQueueRow')
class DeferredQueue extends Table {
  @override
  String get tableName => 'deferred_queue';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get reminderId => integer()();
  IntColumn get instanceId => integer().nullable()();
  TextColumn get title => text()();
  TextColumn get message => text().withDefault(const Constant(''))();
  TextColumn get reason => text()();
  TextColumn get status => text()();
  IntColumn get queuedAtMicros => integer()();
  IntColumn get expiresAtMicros => integer().nullable()();
  IntColumn get resurfacedAtMicros => integer().nullable()();
}

@DataClassName('NoteRow')
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get content => text().withDefault(const Constant(''))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
}

@DataClassName('TimerRow')
class Timers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text()();
  IntColumn get durationSeconds => integer()();
  IntColumn get remainingSeconds => integer()();
  TextColumn get status => text()();
  IntColumn get startedAtMicros => integer().nullable()();
  IntColumn get endsAtMicros => integer().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
}

@DataClassName('MedRow')
class Meds extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get dosage => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get scheduleMinutesOfDay => text()();
  TextColumn get repeatDays => text().withDefault(const Constant(''))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  IntColumn get lastTakenAtMicros => integer().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
}

@DataClassName('MedDoseLogRow')
class MedDoseLogs extends Table {
  @override
  String get tableName => 'med_dose_logs';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get medId =>
      integer().references(Meds, #id, onDelete: KeyAction.cascade)();
  IntColumn get doseIndex => integer()();
  IntColumn get scheduledForMicros => integer()();
  IntColumn get takenAtMicros => integer()();
}

@DataClassName('EventRow')
class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get eventDateMicros => integer()();
  BoolColumn get isBirthday => boolean().withDefault(const Constant(false))();
  BoolColumn get isAllDay => boolean().withDefault(const Constant(false))();
  BoolColumn get recurYearly => boolean().withDefault(const Constant(false))();
  IntColumn get remindBeforeMinutes =>
      integer().withDefault(const Constant(60))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  IntColumn get acknowledgedOccurrenceMicros => integer().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
}

@DataClassName('QuietAppRow')
class QuietApps extends Table {
  TextColumn get packageName => text()();
  TextColumn get displayName => text()();
  IntColumn get addedAtMicros => integer()();

  @override
  Set<Column> get primaryKey => {packageName};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
