import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/features/heads_up_feed.dart';
import 'package:wijit/data/models/medication.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/data/models/schedule_event.dart';
import 'package:wijit/data/wijit_data.dart';
import 'package:wijit/domain/heads_up.dart';

/// Sunday, Dec 13 2026.
DateTime at(int h, [int m = 0, int day = 13]) => DateTime(2026, 12, day, h, m);

void main() {
  late WijitData data;
  late HeadsUpFeed feed;

  setUp(() {
    data = WijitData.inMemory();
    feed = HeadsUpFeed(
      reminders: data.reminders,
      meds: data.meds,
      events: data.events,
    );
  });

  Future<void> addEvent(
    String title,
    DateTime when, {
    int before = 60,
    bool birthday = false,
    bool enabled = true,
  }) => data.events.create(
    ScheduleEventDraft(
      title: title,
      eventDate: when,
      isBirthday: birthday,
      remindBeforeMinutes: before,
      enabled: enabled,
      createdAt: at(8),
    ),
  );

  Future<void> addMed(String name, String dose, int minutes) =>
      data.meds.create(
        MedicationDraft(
          name: name,
          dosage: dose,
          scheduleMinutesOfDay: [minutes],
          createdAt: at(8),
        ),
      );

  Future<void> addAlarm(String title, int minutes, {bool enabled = true}) =>
      data.reminders.create(
        ReminderDraft(
          title: title,
          kind: ReminderKind.alarm,
          priority: ReminderPriority.hard,
          scheduleType: ReminderScheduleType.dailyTime,
          timeOfDayMinutes: minutes,
          enabled: enabled,
          createdAt: at(8),
        ),
      );

  Future<List<String>> titlesAt(DateTime now) async => [
    for (final h in await feed.openAt(now)) h.title,
  ];

  group('events (D48)', () {
    test('open for the event\'s own lead, up to the start', () async {
      await addEvent('Group call', at(19), before: 30);
      expect(await titlesAt(at(18, 29)), isEmpty);
      expect(await titlesAt(at(18, 30)), ['Group call']);
      expect(await titlesAt(at(18, 59)), ['Group call']);
      expect(await titlesAt(at(19)), isEmpty);
    });

    test('a heads-up carries a key unique to that occurrence', () async {
      await addEvent('Group call', at(19));
      final h = (await feed.openAt(at(18, 30))).single;
      expect(h.kind, HeadsUpKind.event);
      expect(h.at, at(19));
      expect(h.allDay, isFalse);
      expect(h.key, contains('event'));
    });

    test('no lead (0 minutes) or a disabled event: no heads-up', () async {
      await addEvent('No lead', at(19), before: 0);
      await addEvent('Off', at(19), enabled: false);
      expect(await titlesAt(at(18, 59)), isEmpty);
    });

    test(
      'a birthday is all day: "today" from 9:00 to 21:00 on the day',
      () async {
        await addEvent(
          "Lola's birthday",
          DateTime(1950, 12, 13),
          birthday: true,
        );
        expect(await titlesAt(at(8, 59)), isEmpty);
        final h = (await feed.openAt(at(9))).single;
        expect(h.kind, HeadsUpKind.birthday);
        expect(h.allDay, isTrue);
        expect(await titlesAt(at(20, 59)), ["Lola's birthday"]);
        expect(await titlesAt(at(21)), isEmpty);
        expect(await titlesAt(at(12, 0, 14)), isEmpty); // the day after
      },
    );
  });

  group('meds and alarms (D48)', () {
    test('a med: an hour before each dose, named with its dose', () async {
      await addMed('Losartan', '50 mg', 20 * 60);
      expect(await titlesAt(at(18, 59)), isEmpty);
      final h = (await feed.openAt(at(19))).single;
      expect(h.kind, HeadsUpKind.med);
      expect(h.title, 'Losartan 50 mg');
      expect(h.at, at(20));
      expect(await titlesAt(at(20)), isEmpty);
    });

    test('a dose already marked taken gets no heads-up', () async {
      await data.meds.create(
        MedicationDraft(
          name: 'Losartan',
          dosage: '50 mg',
          scheduleMinutesOfDay: [20 * 60],
          lastTakenAt: at(19, 5),
          createdAt: at(8),
        ),
      );
      expect(await titlesAt(at(19, 10)), isEmpty);
    });

    test('taken yesterday does not count for today', () async {
      await data.meds.create(
        MedicationDraft(
          name: 'Losartan',
          dosage: '50 mg',
          scheduleMinutesOfDay: [20 * 60],
          lastTakenAt: at(20, 0, 12),
          createdAt: at(8),
        ),
      );
      expect(await titlesAt(at(19, 10)), ['Losartan 50 mg']);
    });

    test('an alarm: half an hour before; a disabled one never', () async {
      await addAlarm('Morning class', 6 * 60 + 30);
      await addAlarm('Off alarm', 6 * 60 + 30, enabled: false);
      expect(await titlesAt(at(5, 59)), isEmpty);
      expect(await titlesAt(at(6)), ['Morning class']);
      expect(await titlesAt(at(6, 30)), isEmpty);
    });

    test('soft reminders are not alarms', () async {
      await data.reminders.create(
        ReminderDraft(
          title: 'Bedtime',
          kind: ReminderKind.bedtime,
          priority: ReminderPriority.soft,
          scheduleType: ReminderScheduleType.dailyTime,
          timeOfDayMinutes: 22 * 60,
          createdAt: at(8),
        ),
      );
      expect(await titlesAt(at(21, 45)), isEmpty);
    });
  });

  test('several open at once come soonest first', () async {
    await addMed('Losartan', '50 mg', 20 * 60);
    await addEvent('Group call', at(19, 30));
    expect(await titlesAt(at(19, 10)), ['Group call', 'Losartan 50 mg']);
  });
}
