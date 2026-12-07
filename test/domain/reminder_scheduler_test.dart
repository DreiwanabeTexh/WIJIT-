import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/reminder_scheduler.dart';

/// Monday 8 Dec 2026 at [h]:[m] (day 0), or a later day.
DateTime at(int h, [int m = 0, int day = 0]) => DateTime(2026, 12, 8 + day, h, m);

final created = at(9);

Reminder reminder({
  ReminderKind kind = ReminderKind.water,
  ReminderPriority priority = ReminderPriority.soft,
  ReminderScheduleType type = ReminderScheduleType.interval,
  int? interval = 60,
  int? time,
  Set<int> days = const {},
  DateTime? oneOffAt,
  bool enabled = true,
}) => Reminder(
  id: 1,
  title: kind.name,
  kind: kind,
  priority: priority,
  scheduleType: type,
  intervalMinutes: type == ReminderScheduleType.interval ? interval : null,
  timeOfDayMinutes: time,
  repeatDays: days,
  scheduledAt: oneOffAt,
  enabled: enabled,
  createdAt: created,
  updatedAt: created,
);

ReminderInstance instance(
  ReminderInstanceStatus status, {
  required DateTime scheduledFor,
  required DateTime updatedAt,
  DateTime? actedAt,
}) => ReminderInstance(
  id: 1,
  reminderId: 1,
  scheduledFor: scheduledFor,
  status: status,
  snoozedUntil: status == ReminderInstanceStatus.snoozed
      ? updatedAt.add(const Duration(minutes: 15))
      : null,
  actedAt: actedAt,
  updatedAt: updatedAt,
);

ScheduleDecision decide(
  Reminder r,
  DateTime now, {
  ReminderInstance? latest,
  int? bedtime,
}) => decideSchedule(
  reminder: r,
  latest: latest,
  now: now,
  bedtimeMinutes: bedtime,
);

void main() {
  group('only soft reminders are scheduled here (US5, FR-002)', () {
    final longAfter = at(12, 0, 3);

    for (final kind in [
      ReminderKind.alarm,
      ReminderKind.med,
      ReminderKind.event,
      ReminderKind.timer,
      ReminderKind.custom,
    ]) {
      test('a hard ${kind.name} is never due (delivered natively, D9)', () {
        final r = reminder(kind: kind, priority: ReminderPriority.hard);
        expect(decide(r, longAfter), isA<NotDue>());
      });
    }

    test('a disabled soft reminder is never due', () {
      expect(decide(reminder(enabled: false), longAfter), isA<NotDue>());
    });

    test('screen time is never due until Dev 1 adds its fact (D6)', () {
      expect(
        decide(reminder(kind: ReminderKind.screenTime), longAfter),
        isA<NotDue>(),
      );
    });
  });

  group('interval rhythm (US1, FR-003, FR-004, D20)', () {
    final water = reminder();

    test('with no instance yet, due one interval after it was created', () {
      expect(decide(water, at(9, 59)), isA<NotDue>());
      expect(
        decide(water, at(10)),
        isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(10)),
      );
    });

    test('done at 10:20: not due at 11:19, due at 11:20', () {
      final done = instance(
        ReminderInstanceStatus.acted,
        scheduledFor: at(10),
        updatedAt: at(10, 20),
        actedAt: at(10, 20),
      );
      expect(decide(water, at(11, 19), latest: done), isA<NotDue>());
      expect(
        decide(water, at(11, 20), latest: done),
        isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(11, 20)),
      );
    });

    for (final status in [
      ReminderInstanceStatus.pending,
      ReminderInstanceStatus.shown,
      ReminderInstanceStatus.snoozed,
    ]) {
      test('a ${status.name} instance is still open, so not due again', () {
        final open = instance(status, scheduledFor: at(10), updatedAt: at(10));
        expect(decide(water, at(15), latest: open), isA<NotDue>());
      });
    }

    for (final status in [
      ReminderInstanceStatus.retracted,
      ReminderInstanceStatus.suppressed,
      ReminderInstanceStatus.dismissed,
    ]) {
      test('${status.name} at 10:00 counts as handled: next due 11:00', () {
        final handled = instance(status, scheduledFor: at(10), updatedAt: at(10));
        expect(decide(water, at(10, 59), latest: handled), isA<NotDue>());
        expect(
          decide(water, at(11), latest: handled),
          isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(11)),
        );
      });
    }
  });
}
