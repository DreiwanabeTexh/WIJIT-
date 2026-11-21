import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/medication.dart';
import 'package:wijit/data/models/note.dart';
import 'package:wijit/data/models/schedule_event.dart';
import 'package:wijit/data/models/timer_entry.dart';

void main() {
  final t0 = DateTime(2026, 11, 22, 8, 0);
  final t1 = DateTime(2026, 11, 22, 8, 25);

  group('Note & NoteDraft', () {
    test(
      'trims title, rejects empty title, supports equality and copyWith',
      () {
        final draft = NoteDraft(
          title: '  Grocery list  ',
          content: 'Water, oats',
          createdAt: t0,
        );
        expect(draft.title, 'Grocery list');
        expect(draft.updatedAt, t0);

        expect(
          () => NoteDraft(title: '   ', content: 'body', createdAt: t0),
          throwsArgumentError,
        );

        final note = Note(
          id: 1,
          title: 'Grocery list',
          content: 'Water, oats',
          isPinned: false,
          createdAt: t0,
          updatedAt: t0,
        );
        expect(note, equals(note.copyWith()));
        expect(note.copyWith(isPinned: true).isPinned, isTrue);
      },
    );
  });

  group('TimerEntry & TimerEntryDraft', () {
    test('validates duration, remaining bounds, and running endsAt', () {
      final draft = TimerEntryDraft(
        label: '  Study sprint  ',
        durationSeconds: 1500,
        createdAt: t0,
      );
      expect(draft.label, 'Study sprint');
      expect(draft.remainingSeconds, 1500);
      expect(draft.status, TimerStatus.idle);

      expect(
        () => TimerEntryDraft(label: '', durationSeconds: 60, createdAt: t0),
        throwsArgumentError,
      );
      expect(
        () => TimerEntryDraft(label: 'Zero', durationSeconds: 0, createdAt: t0),
        throwsArgumentError,
      );
      expect(
        () => TimerEntryDraft(
          label: 'Bad remaining',
          durationSeconds: 60,
          remainingSeconds: 61,
          createdAt: t0,
        ),
        throwsArgumentError,
      );
      expect(
        () => TimerEntryDraft(
          label: 'Running without endsAt',
          durationSeconds: 60,
          status: TimerStatus.running,
          createdAt: t0,
        ),
        throwsArgumentError,
      );

      final running = TimerEntry(
        id: 1,
        label: 'Study sprint',
        durationSeconds: 1500,
        remainingSeconds: 1500,
        status: TimerStatus.running,
        startedAt: t0,
        endsAt: t1,
        createdAt: t0,
        updatedAt: t0,
      );
      expect(running, equals(running.copyWith()));
    });
  });

  group('Medication & MedicationDraft', () {
    test(
      'normalizes sorted unique schedule times and validates constraints',
      () {
        final draft = MedicationDraft(
          name: '  Vitamin C  ',
          dosage: '  500 mg  ',
          scheduleMinutesOfDay: const [1200, 480, 480],
          repeatDays: const {1, 3, 5},
          createdAt: t0,
        );
        expect(draft.name, 'Vitamin C');
        expect(draft.dosage, '500 mg');
        expect(draft.scheduleMinutesOfDay, [480, 1200]);

        expect(
          () => MedicationDraft(
            name: '',
            dosage: '500 mg',
            scheduleMinutesOfDay: const [480],
            createdAt: t0,
          ),
          throwsArgumentError,
        );
        expect(
          () => MedicationDraft(
            name: 'Med',
            dosage: ' ',
            scheduleMinutesOfDay: const [480],
            createdAt: t0,
          ),
          throwsArgumentError,
        );
        expect(
          () => MedicationDraft(
            name: 'Med',
            dosage: '1 pill',
            scheduleMinutesOfDay: const [],
            createdAt: t0,
          ),
          throwsArgumentError,
        );
        expect(
          () => MedicationDraft(
            name: 'Med',
            dosage: '1 pill',
            scheduleMinutesOfDay: const [1440],
            createdAt: t0,
          ),
          throwsArgumentError,
        );
        expect(
          () => MedicationDraft(
            name: 'Med',
            dosage: '1 pill',
            scheduleMinutesOfDay: const [480],
            repeatDays: const {9},
            createdAt: t0,
          ),
          throwsArgumentError,
        );
      },
    );
  });

  group('ScheduleEvent & yearly birthday recurrence', () {
    test('validates title and non-negative remindBeforeMinutes', () {
      expect(
        () => ScheduleEventDraft(title: ' ', eventDate: t0, createdAt: t0),
        throwsArgumentError,
      );
      expect(
        () => ScheduleEventDraft(
          title: 'Defense',
          eventDate: t0,
          remindBeforeMinutes: -1,
          createdAt: t0,
        ),
        throwsArgumentError,
      );
    });

    test('one-off event returns eventDate if on/after from, else null', () {
      final event = ScheduleEvent(
        id: 1,
        title: 'Final Defense',
        eventDate: DateTime(2026, 12, 5, 14, 0),
        createdAt: t0,
        updatedAt: t0,
      );
      expect(
        event.nextOccurrenceOnOrAfter(DateTime(2026, 12, 1)),
        DateTime(2026, 12, 5, 14, 0),
      );
      expect(
        event.nextOccurrenceOnOrAfter(DateTime(2026, 12, 5, 14, 1)),
        isNull,
      );
    });

    test('yearly birthday rolls into next year when date passed', () {
      final bday = ScheduleEvent(
        id: 2,
        title: 'Friend Birthday',
        eventDate: DateTime(2004, 3, 15, 9, 0),
        isBirthday: true,
        isAllDay: true,
        recurYearly: true,
        createdAt: t0,
        updatedAt: t0,
      );
      expect(
        bday.nextOccurrenceOnOrAfter(DateTime(2026, 3, 1)),
        DateTime(2026, 3, 15, 9, 0),
      );
      expect(
        bday.nextOccurrenceOnOrAfter(DateTime(2026, 3, 16)),
        DateTime(2027, 3, 15, 9, 0),
      );
    });

    test(
      'leap-day birthday (Feb 29) maps to Feb 28 in non-leap years and Feb 29 in leap years',
      () {
        final leapBday = ScheduleEvent(
          id: 3,
          title: 'Leap Year Birthday',
          eventDate: DateTime(2000, 2, 29, 9, 0),
          isBirthday: true,
          isAllDay: true,
          recurYearly: true,
          createdAt: t0,
          updatedAt: t0,
        );
        // 2026 is not a leap year -> Feb 28
        expect(
          leapBday.nextOccurrenceOnOrAfter(DateTime(2026, 2, 1)),
          DateTime(2026, 2, 28, 9, 0),
        );
        // 2028 is a leap year -> Feb 29
        expect(
          leapBday.nextOccurrenceOnOrAfter(DateTime(2028, 2, 1)),
          DateTime(2028, 2, 29, 9, 0),
        );
      },
    );
  });
}
