import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/medication.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/models/schedule_event.dart';
import 'package:wijit/ui/app/reminder_types.dart';
import 'package:wijit/ui/app/today.dart';
import 'package:wijit/ui/app/ui_prefs.dart';

final _t0 = DateTime(2026, 1, 1);

Reminder _rem(
  int id,
  ReminderKind kind,
  ReminderScheduleType st, {
  int? interval,
  int? tod,
  Set<int> days = const {},
  bool enabled = true,
}) => Reminder(
  id: id,
  title: 'R$id',
  kind: kind,
  priority: ReminderPriority.soft,
  scheduleType: st,
  intervalMinutes: interval,
  timeOfDayMinutes: tod,
  repeatDays: days,
  enabled: enabled,
  createdAt: _t0,
  updatedAt: _t0,
);

void main() {
  // Tuesday 8 Dec 2026, 13:52.
  final now = DateTime(2026, 12, 8, 13, 52);

  test('soft interval shows the next slot inside active hours', () {
    final prefs = UiPrefs.memory()
      ..setExtra(1, const ReminderExtra(start: 540, end: 1260));
    final items = buildToday(
      now: now,
      reminders: [
        _rem(
          1,
          ReminderKind.water,
          ReminderScheduleType.interval,
          interval: 120,
        ),
      ],
      meds: [],
      events: [],
      prefs: prefs,
    );
    expect(
      items.single.minutes,
      900,
    ); // 9:00 + 3*2h = 15:00 is the first slot after 13:52
    expect(items.single.type, WjType.water);
  });

  test('alarms only on their weekdays; disabled ones are skipped', () {
    final items = buildToday(
      now: now,
      reminders: [
        _rem(
          2,
          ReminderKind.alarm,
          ReminderScheduleType.weeklyDays,
          tod: 420,
          days: {1, 2, 3, 4, 5},
        ),
        _rem(
          3,
          ReminderKind.alarm,
          ReminderScheduleType.weeklyDays,
          tod: 570,
          days: {6, 7},
        ),
        _rem(
          4,
          ReminderKind.alarm,
          ReminderScheduleType.weeklyDays,
          tod: 600,
          days: {2},
          enabled: false,
        ),
      ],
      meds: [],
      events: [],
      prefs: UiPrefs.memory(),
    );
    expect(items.map((i) => i.key), ['rem:2']);
  });

  test('each med dose is a row; events today only; sorted by time', () {
    final med = Medication(
      id: 5,
      name: 'Iron',
      dosage: '1 tablet',
      scheduleMinutesOfDay: const [1200, 480],
      createdAt: _t0,
      updatedAt: _t0,
    );
    final ev = ScheduleEvent(
      id: 6,
      title: 'Study group',
      eventDate: DateTime(2026, 12, 8, 16),
      createdAt: _t0,
      updatedAt: _t0,
    );
    final other = ScheduleEvent(
      id: 7,
      title: 'Later',
      eventDate: DateTime(2026, 12, 9, 16),
      createdAt: _t0,
      updatedAt: _t0,
    );
    final bday = ScheduleEvent(
      id: 8,
      title: "Mom's birthday",
      eventDate: DateTime(1970, 12, 8),
      isBirthday: true,
      isAllDay: true,
      recurYearly: true,
      createdAt: _t0,
      updatedAt: _t0,
    );
    final items = buildToday(
      now: now,
      reminders: [],
      meds: [med],
      events: [ev, other, bday],
      prefs: UiPrefs.memory(),
    );
    expect(items.map((i) => i.title), [
      'Take Iron (1 tablet)',
      "Mom's birthday",
      'Study group',
      'Take Iron (1 tablet)',
    ]);
    expect(items.first.doseIndex, 0); // Medication sorts dose times
    expect(items[1].type, WjType.birthday);
  });

  test('partOfDay', () {
    expect(partOfDay(DateTime(2026, 1, 1, 8)), TimeOfDayPart.morning);
    expect(partOfDay(DateTime(2026, 1, 1, 13)), TimeOfDayPart.afternoon);
    expect(partOfDay(DateTime(2026, 1, 1, 18)), TimeOfDayPart.evening);
    expect(partOfDay(DateTime(2026, 1, 1, 23)), TimeOfDayPart.night);
  });

  group('upNextIndex', () {
    TodayItem item(String key, int minutes) =>
        TodayItem(key: key, minutes: minutes, type: WjType.alarm, title: key);
    final items = [
      item('jog', 6 * 60),
      item('meds', 13 * 60),
      item('call', 19 * 60),
    ];

    test('skips what already passed today, even if not marked done', () {
      // 13:52: the 6:00 jog is over, so the 19:00 call is up next.
      expect(upNextIndex(items, now, (_) => false), 2);
    });

    test('skips what is done', () {
      final early = DateTime(2026, 12, 8, 5);
      expect(upNextIndex(items, early, (t) => t.key == 'jog'), 1);
    });

    test('something due this very minute is still up next', () {
      final at13 = DateTime(2026, 12, 8, 13);
      expect(upNextIndex(items, at13, (_) => false), 1);
    });

    test('nothing left today means no Up next', () {
      final late = DateTime(2026, 12, 8, 22);
      expect(upNextIndex(items, late, (_) => false), -1);
    });
  });
}
