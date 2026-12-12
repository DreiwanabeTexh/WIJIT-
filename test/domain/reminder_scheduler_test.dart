import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/reminder_scheduler.dart';
import 'package:wijit/platform/nudge_settings.dart';

import 'test_reminders.dart';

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
  ActiveHours? hours,
  DateTime? since,
}) => decideSchedule(
  reminder: r,
  latest: latest,
  now: now,
  bedtimeMinutes: bedtime,
  activeHours: hours,
  screenOnSince: since,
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

    test('screen time with no screen-on fact is never due (D6)', () {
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
        final handled = instance(
          status,
          scheduledFor: at(10),
          updatedAt: at(10),
        );
        expect(decide(water, at(10, 59), latest: handled), isA<NotDue>());
        expect(
          decide(water, at(11), latest: handled),
          isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(11)),
        );
      });
    }
  });

  group('timed schedules (US2, FR-005, FR-006)', () {
    final bedtime = reminder(
      kind: ReminderKind.bedtime,
      type: ReminderScheduleType.dailyTime,
      time: 23 * 60,
    );
    final yesterdays = instance(
      ReminderInstanceStatus.acted,
      scheduledFor: at(23, 0, -1),
      updatedAt: at(23, 5, -1),
      actedAt: at(23, 5, -1),
    );

    test('daily 23:00: not due at 22:59, due at 23:00 today', () {
      expect(decide(bedtime, at(22, 59), latest: yesterdays), isA<NotDue>());
      expect(
        decide(bedtime, at(23), latest: yesterdays),
        isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(23)),
      );
    });

    test('daily: the first one is the first 23:00 after it was created', () {
      expect(
        decide(bedtime, at(23)),
        isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(23)),
      );
    });

    test('daily: already handled today, so not due again until tomorrow', () {
      final today = instance(
        ReminderInstanceStatus.acted,
        scheduledFor: at(23),
        updatedAt: at(23, 5),
        actedAt: at(23, 5),
      );
      expect(decide(bedtime, at(23, 30), latest: today), isA<NotDue>());
      expect(
        decide(bedtime, at(23, 0, 1), latest: today),
        isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(23, 0, 1)),
      );
    });

    final monWed = reminder(
      kind: ReminderKind.custom,
      type: ReminderScheduleType.weeklyDays,
      time: 8 * 60,
      days: {DateTime.monday, DateTime.wednesday},
    );

    test('weekly Mon/Wed 08:00: not due on Tuesday, due on Wednesday', () {
      expect(decide(monWed, at(8)), isA<NotDue>()); // Tuesday
      expect(
        decide(monWed, at(8, 0, 1)), // Wednesday
        isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(8, 0, 1)),
      );
    });

    final oneOff = reminder(
      kind: ReminderKind.custom,
      type: ReminderScheduleType.oneOff,
      oneOffAt: at(15),
    );

    test('one-off: due at its time', () {
      expect(decide(oneOff, at(14, 59)), isA<NotDue>());
      expect(
        decide(oneOff, at(15)),
        isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(15)),
      );
    });

    test('one-off: never due again once handled', () {
      final done = instance(
        ReminderInstanceStatus.acted,
        scheduledFor: at(15),
        updatedAt: at(15, 1),
        actedAt: at(15, 1),
      );
      expect(decide(oneOff, at(9, 0, 2), latest: done), isA<NotDue>());
    });
  });

  group('missed nudges are shown only while fresh (US4, FR-008, D7, D22)', () {
    final bedtime = reminder(
      kind: ReminderKind.bedtime,
      type: ReminderScheduleType.dailyTime,
      time: 23 * 60,
    );
    final yesterdays = instance(
      ReminderInstanceStatus.acted,
      scheduledFor: at(23, 0, -1),
      updatedAt: at(23, 5, -1),
      actedAt: at(23, 5, -1),
    );

    test('bedtime due 23:00, back at 00:30: still shown (within 2 h)', () {
      expect(
        decide(bedtime, at(0, 30, 1), latest: yesterdays),
        isA<Due>().having((d) => d.scheduledFor, 'scheduledFor', at(23)),
      );
    });

    test('bedtime due 23:00, back at 01:00: missed', () {
      expect(
        decide(bedtime, at(1, 0, 1), latest: yesterdays),
        isA<Missed>().having((d) => d.scheduledFor, 'scheduledFor', at(23)),
      );
    });

    test('water due 11:00: still shown at 11:59, missed at 12:00', () {
      final done = instance(
        ReminderInstanceStatus.acted,
        scheduledFor: at(10),
        updatedAt: at(10),
        actedAt: at(10),
      );
      expect(decide(reminder(), at(11, 59), latest: done), isA<Due>());
      expect(
        decide(reminder(), at(12), latest: done),
        isA<Missed>().having((d) => d.scheduledFor, 'scheduledFor', at(11)),
      );
    });

    test('offline for days: only the latest occurrence is judged', () {
      final threeDaysAgo = instance(
        ReminderInstanceStatus.acted,
        scheduledFor: at(23, 0, -3),
        updatedAt: at(23, 0, -3),
        actedAt: at(23, 0, -3),
      );
      expect(
        decide(bedtime, at(10), latest: threeDaysAgo),
        isA<Missed>().having(
          (d) => d.scheduledFor,
          'scheduledFor',
          at(23, 0, -1),
        ),
      );
    });

    test('a one-off custom reminder is missed 2 h after its time', () {
      final oneOff = reminder(
        kind: ReminderKind.custom,
        type: ReminderScheduleType.oneOff,
        oneOffAt: at(15),
      );
      expect(decide(oneOff, at(16, 59)), isA<Due>());
      expect(decide(oneOff, at(17)), isA<Missed>());
    });
  });

  group('interval nudges pause after bedtime (US3, FR-007, D21)', () {
    const bedtime23 = 23 * 60;
    ReminderInstance doneAt(DateTime t) => instance(
      ReminderInstanceStatus.acted,
      scheduledFor: t,
      updatedAt: t,
      actedAt: t,
    );
    DateTime? dueAt(ScheduleDecision d) => d is Due ? d.scheduledFor : null;

    test('water due 23:30 waits until 06:00', () {
      final done = doneAt(at(22, 30));
      expect(
        decide(reminder(), at(23, 30), latest: done, bedtime: bedtime23),
        isA<NotDue>(),
      );
      expect(
        dueAt(
          decide(reminder(), at(6, 0, 1), latest: done, bedtime: bedtime23),
        ),
        at(6, 0, 1),
      );
    });

    test('due exactly at bedtime is paused', () {
      final done = doneAt(at(22));
      expect(
        decide(reminder(), at(23), latest: done, bedtime: bedtime23),
        isA<NotDue>(),
      );
    });

    test('due exactly at 06:00 is not paused', () {
      final done = doneAt(at(5, 0, 1));
      expect(
        dueAt(
          decide(reminder(), at(6, 0, 1), latest: done, bedtime: bedtime23),
        ),
        at(6, 0, 1),
      );
    });

    test('bedtime after midnight (01:00) winds down 00:00-06:00 only', () {
      expect(
        dueAt(
          decide(
            reminder(),
            at(23, 30),
            latest: doneAt(at(22, 30)),
            bedtime: 60,
          ),
        ),
        at(23, 30),
      );
      expect(
        decide(
          reminder(),
          at(0, 30, 1),
          latest: doneAt(at(23, 30)),
          bedtime: 60,
        ),
        isA<NotDue>(),
      );
    });

    test('the hour before bedtime winds down: water due 22:30 waits (D44)', () {
      final done = doneAt(at(21, 30));
      expect(
        decide(reminder(), at(22, 30), latest: done, bedtime: bedtime23),
        isA<NotDue>(),
      );
      expect(
        dueAt(
          decide(reminder(), at(6, 0, 1), latest: done, bedtime: bedtime23),
        ),
        at(6, 0, 1),
      );
    });

    test('a morning bedtime (07:00, a night-shift sleeper) pauses nothing', () {
      expect(
        dueAt(
          decide(reminder(), at(14), latest: doneAt(at(13)), bedtime: 7 * 60),
        ),
        at(14),
      );
    });

    test('just before the wind-down hour water still shows (D44)', () {
      expect(
        dueAt(
          decide(
            reminder(),
            at(21, 59),
            latest: doneAt(at(20, 59)),
            bedtime: bedtime23,
          ),
        ),
        at(21, 59),
      );
    });

    test('no bedtime reminder: water follows its interval all night', () {
      expect(
        dueAt(decide(reminder(), at(23, 30), latest: doneAt(at(22, 30)))),
        at(23, 30),
      );
    });

    test('bedtime and timed custom reminders are not paused', () {
      final bedtimeReminder = reminder(
        kind: ReminderKind.bedtime,
        type: ReminderScheduleType.dailyTime,
        time: bedtime23,
      );
      final at2am = reminder(
        kind: ReminderKind.custom,
        type: ReminderScheduleType.dailyTime,
        time: 2 * 60,
      );
      expect(
        dueAt(decide(bedtimeReminder, at(23), bedtime: bedtime23)),
        at(23),
      );
      expect(
        dueAt(decide(at2am, at(2, 0, 1), bedtime: bedtime23)),
        at(2, 0, 1),
      );
    });
  });

  group("the user's active hours (task A)", () {
    // Water every 60 min from 09:00, so due at 10:00.
    test('outside the active hours a due nudge is not due', () {
      final hours = ActiveHours(12 * 60, 17 * 60);
      expect(decide(reminder(), at(10, 30), hours: hours), isA<NotDue>());
    });

    test('inside the active hours it is due as usual', () {
      final hours = ActiveHours(9 * 60, 17 * 60);
      expect(decide(reminder(), at(10, 30), hours: hours), isA<Due>());
    });

    test('no active hours set means no limit', () {
      expect(decide(reminder(), at(10, 30)), isA<Due>());
    });

    group('a window past midnight (22:00 to 06:00)', () {
      final night = ActiveHours(22 * 60, 6 * 60);
      Reminder daily(int h) => reminder(
        kind: ReminderKind.custom,
        type: ReminderScheduleType.dailyTime,
        time: h * 60,
      );

      test('23:00 is inside', () {
        expect(decide(daily(23), at(23, 10), hours: night), isA<Due>());
      });

      test('07:00 is outside', () {
        expect(decide(daily(7), at(7, 10, 1), hours: night), isA<NotDue>());
      });
    });
  });

  group('screen time: minutes of unbroken use (task B, D6)', () {
    // 45 min of use, in a session that began at 10:00: due at 10:45.
    final screen = reminder(kind: ReminderKind.screenTime, interval: 45);
    final session = at(10);

    test('below the threshold it is not due', () {
      expect(decide(screen, at(10, 44), since: session), isA<NotDue>());
    });

    test('at the threshold it is due', () {
      final d = decide(screen, at(10, 45), since: session);
      expect(d, isA<Due>());
      expect((d as Due).scheduledFor, at(10, 45));
    });

    test('above the threshold it is still due, never missed', () {
      final d = decide(screen, at(14), since: session);
      expect((d as Due).scheduledFor, at(10, 45));
    });

    test('unknown screen-on time: not due', () {
      expect(decide(screen, at(14)), isA<NotDue>());
    });

    for (final status in [
      ReminderInstanceStatus.acted,
      ReminderInstanceStatus.retracted,
      ReminderInstanceStatus.dismissed,
    ]) {
      test('once per session: after it was ${status.name}, not again', () {
        final handled = instance(
          status,
          scheduledFor: at(10, 45),
          updatedAt: at(10, 50),
        );
        expect(
          decide(screen, at(12), since: session, latest: handled),
          isA<NotDue>(),
        );
      });
    }

    test('a new unlock starts a new session and a new count', () {
      final handled = instance(
        ReminderInstanceStatus.acted,
        scheduledFor: at(10, 45),
        updatedAt: at(10, 50),
      );
      final unlock = at(12);
      expect(
        decide(screen, at(12, 44), since: unlock, latest: handled),
        isA<NotDue>(),
      );
      final d = decide(screen, at(12, 45), since: unlock, latest: handled);
      expect((d as Due).scheduledFor, at(12, 45));
    });

    test('outside its active hours it is not due', () {
      expect(
        decide(
          screen,
          at(11),
          since: session,
          hours: ActiveHours(12 * 60, 17 * 60),
        ),
        isA<NotDue>(),
      );
    });
  });
}
