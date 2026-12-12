import '../../data/models/medication.dart';
import '../../data/models/reminder.dart';
import '../../data/models/schedule_event.dart';
import '../../platform/nudge_settings.dart';
import '../widgets/ojo.dart';
import 'app_controller.dart';
import 'format.dart';
import 'reminder_types.dart';
import 'ui_prefs.dart';

/// Where an edited reminder is stored.
enum DraftSource { reminder, med, event }

/// The editor's working copy of any reminder type (soft nudge, alarm, med, event, birthday).
class EditDraft {
  EditDraft({
    required this.type,
    required this.title,
    this.id,
    this.enabled = true,
    String? message,
    OjoPose? pose,
    this.intervalMinutes = 60,
    this.start = 9 * 60, // defaultActiveHours
    this.end = 21 * 60,
    this.time = 840,
    Set<int>? days,
    DateTime? date,
    this.dosage = '',
    this.headsUpMinutes = 60,
  }) : message = message ?? type.info.presets.first,
       pose = pose ?? type.info.pose,
       days = days ?? {},
       date = date ?? DateTime.now();

  final WjType type;
  final int? id;
  String title;
  bool enabled;
  String message;
  OjoPose pose;
  int intervalMinutes;
  int start, end;
  int time;
  Set<int> days;
  DateTime date;
  String dosage;

  /// Events: how long before it OJO gives a heads-up (0 = off).
  int headsUpMinutes;

  /// The user picked "Custom" for the interval. Null = not chosen yet, so it
  /// follows whether the value matches a preset chip.
  bool? customInterval;

  bool get isNew => id == null;
  bool get soft => type.info.soft;
  DraftSource get source => switch (type) {
    WjType.meds => DraftSource.med,
    WjType.event || WjType.birthday => DraftSource.event,
    _ => DraftSource.reminder,
  };

  /// Bedtime is a daily time, the other soft nudges repeat on an interval.
  bool get usesInterval => soft && type != WjType.bedtime;

  /// Message and pose are stored for reminders (soft nudges and alarms).
  bool get hasMessage => source == DraftSource.reminder;
  bool get hasDays => type == WjType.alarm || type == WjType.meds;
  bool get hasDate => source == DraftSource.event;

  String get summary {
    if (usesInterval) {
      final (prefix, _) = intervalOptions[type]!;
      return '$prefix ${intervalChip(intervalMinutes)} · ${fmtTime(start)} – ${fmtTime(end)}';
    }
    if (type == WjType.bedtime) return 'Bedtime at ${fmtTime(time)}';
    if (type == WjType.birthday) return '${fmtDate(date)} · every year';
    if (type == WjType.event) return '${fmtTime(time)} · ${fmtDate(date)}';
    return '${fmtTime(time)} · ${fmtDays(days)}';
  }

  /// A fresh draft for the Add flow (the design's `blank()`).
  factory EditDraft.blank(WjType type, {DateTime? now}) {
    final today = now ?? DateTime.now();
    return switch (type) {
      WjType.water || WjType.stretch || WjType.screen => EditDraft(
        type: type,
        title: type.info.long,
        intervalMinutes: chipMinutes(intervalOptions[type]!.$2[1]),
      ),
      WjType.bedtime => EditDraft(
        type: type,
        title: type.info.long,
        time: 22 * 60 + 30,
      ),
      WjType.alarm => EditDraft(
        type: type,
        title: 'Alarm',
        time: 420,
        days: {1, 2, 3, 4, 5},
      ),
      WjType.meds => EditDraft(
        type: type,
        title: '',
        time: 480,
        days: {1, 2, 3, 4, 5, 6, 7},
      ),
      WjType.event => EditDraft(
        type: type,
        title: '',
        time: 18 * 60,
        date: today.add(const Duration(days: 1)),
      ),
      WjType.birthday => EditDraft(
        type: type,
        title: '',
        time: 540,
        date: today,
      ),
    };
  }

  factory EditDraft.fromReminder(Reminder r, UiPrefs prefs) {
    final type = typeForKind(r.kind) ?? WjType.water;
    final extra = prefs.extraFor(r.id);
    return EditDraft(
      type: type,
      id: r.id,
      title: r.title,
      enabled: r.enabled,
      message: r.message.isEmpty ? null : r.message,
      pose: extra.pose,
      intervalMinutes: r.intervalMinutes ?? 60,
      start: extra.start ?? defaultActiveHours.startMinute,
      end: extra.end ?? defaultActiveHours.endMinute,
      time: r.timeOfDayMinutes ?? 420,
      days: Set.of(r.repeatDays),
    );
  }

  factory EditDraft.fromMed(Medication m) => EditDraft(
    type: WjType.meds,
    id: m.id,
    title: m.name,
    enabled: m.enabled,
    time: m.scheduleMinutesOfDay.isEmpty ? 480 : m.scheduleMinutesOfDay.first,
    days: Set.of(m.repeatDays),
    dosage: m.dosage,
  );

  factory EditDraft.fromEvent(ScheduleEvent e) => EditDraft(
    type: e.isBirthday ? WjType.birthday : WjType.event,
    id: e.id,
    title: e.title,
    enabled: e.enabled,
    time: e.eventDate.hour * 60 + e.eventDate.minute,
    date: e.eventDate,
    headsUpMinutes: e.remindBeforeMinutes,
  );
}

/// Saves a draft through Dev 3's view-models (which also arm hard alarms natively).
/// Returns an error message for a toast, or null when saved.
Future<String?> saveDraft(AppController app, EditDraft d) async {
  final m = app.models;
  if (m == null) return 'Storage is not ready yet.';
  final now = app.clock.now();
  final title = d.title.trim().isEmpty ? d.type.info.long : d.title.trim();
  try {
    switch (d.source) {
      case DraftSource.reminder:
        final days = d.days.isEmpty ? {1, 2, 3, 4, 5, 6, 7} : d.days;
        int id;
        if (d.type == WjType.alarm) {
          if (d.isNew) {
            id = (await m.alarms.addAlarm(
              title: title,
              timeOfDayMinutes: d.time,
              repeatDays: days,
              message: d.message,
            )).id;
          } else {
            final old = m.alarms.alarms.firstWhere((a) => a.id == d.id);
            await m.alarms.editAlarm(
              old.copyWith(
                title: title,
                message: d.message,
                timeOfDayMinutes: d.time,
                repeatDays: days,
                scheduleType: ReminderScheduleType.weeklyDays,
                enabled: d.enabled,
                updatedAt: now,
              ),
            );
            id = old.id;
          }
        } else {
          final interval = d.usesInterval;
          if (d.isNew) {
            id = (await m.reminders.create(
              ReminderDraft(
                title: title,
                message: d.message,
                kind: d.type.kind,
                priority: ReminderPriority.soft,
                scheduleType: interval
                    ? ReminderScheduleType.interval
                    : ReminderScheduleType.dailyTime,
                intervalMinutes: interval ? d.intervalMinutes : null,
                timeOfDayMinutes: interval ? null : d.time,
                enabled: d.enabled,
                createdAt: now,
              ),
            )).id;
          } else {
            final old = (await m.reminders.getById(d.id!))!;
            await m.reminders.update(
              old.copyWith(
                title: title,
                message: d.message,
                enabled: d.enabled,
                scheduleType: interval
                    ? ReminderScheduleType.interval
                    : ReminderScheduleType.dailyTime,
                intervalMinutes: interval ? d.intervalMinutes : null,
                timeOfDayMinutes: interval ? null : d.time,
                updatedAt: now,
              ),
            );
            id = old.id;
          }
          await m.hub.refreshSilently();
        }
        app.prefs.setExtra(
          id,
          ReminderExtra(
            pose: d.pose,
            start: d.usesInterval ? d.start : null,
            end: d.usesInterval ? d.end : null,
          ),
        );
      case DraftSource.med:
        if (d.isNew) {
          await m.meds.addMedication(
            name: title,
            dosage: d.dosage.trim(),
            scheduleMinutesOfDay: [d.time],
            repeatDays: d.days,
          );
        } else {
          final old = m.meds.medications.firstWhere((x) => x.id == d.id);
          final times = [...old.scheduleMinutesOfDay];
          times.isEmpty ? times.add(d.time) : times[0] = d.time;
          await m.meds.editMedication(
            old.copyWith(
              name: title,
              dosage: d.dosage.trim(),
              scheduleMinutesOfDay: times,
              repeatDays: d.days,
              enabled: d.enabled,
              updatedAt: now,
            ),
          );
        }
      case DraftSource.event:
        final birthday = d.type == WjType.birthday;
        final at = birthday
            ? DateTime(d.date.year, d.date.month, d.date.day)
            : DateTime(
                d.date.year,
                d.date.month,
                d.date.day,
                d.time ~/ 60,
                d.time % 60,
              );
        if (d.isNew) {
          await m.events.addEvent(
            title: title,
            eventDate: at,
            isBirthday: birthday,
            isAllDay: birthday,
            recurYearly: birthday,
            remindBeforeMinutes: d.headsUpMinutes,
          );
        } else {
          final old = m.events.events.firstWhere((x) => x.id == d.id);
          await m.events.editEvent(
            old.copyWith(
              title: title,
              eventDate: at,
              remindBeforeMinutes: d.headsUpMinutes,
              enabled: d.enabled,
              updatedAt: now,
            ),
          );
        }
    }
  } on ArgumentError catch (e) {
    return 'Hmm, that does not look right: ${e.message}';
  } catch (_) {
    return 'Could not save. Try again?';
  }
  return null;
}

/// Turns a reminder of any type on or off.
Future<void> setDraftEnabled(AppController app, EditDraft d, bool on) async {
  final m = app.models!;
  switch (d.source) {
    case DraftSource.reminder:
      d.type == WjType.alarm
          ? await m.alarms.toggleAlarm(d.id!, on)
          : await m.hub.toggleQuickReminder(d.id!, on);
    case DraftSource.med:
      await m.meds.toggleMedication(d.id!, on);
    case DraftSource.event:
      final old = m.events.events.firstWhere((x) => x.id == d.id);
      await m.events.editEvent(
        old.copyWith(enabled: on, updatedAt: app.clock.now()),
      );
  }
}

Future<void> deleteDraft(AppController app, EditDraft d) async {
  final m = app.models!;
  switch (d.source) {
    case DraftSource.reminder:
      if (d.type == WjType.alarm) {
        await m.alarms.deleteAlarm(d.id!);
      } else {
        await m.reminders.delete(d.id!);
        await m.hub.refreshSilently();
      }
    case DraftSource.med:
      await m.meds.deleteMedication(d.id!);
    case DraftSource.event:
      await m.events.deleteEvent(d.id!);
  }
}
