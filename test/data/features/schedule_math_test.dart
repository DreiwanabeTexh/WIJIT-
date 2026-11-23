import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/features/schedule_math.dart';

void main() {
  group('nextDailyOrWeeklyOccurrence', () {
    test(
      'returns same day when time is still ahead, next day when equal or passed',
      () {
        // Monday 2026-11-23 08:00
        final mon0800 = DateTime(2026, 11, 23, 8, 0);

        // 08:30 is ahead today
        expect(
          nextDailyOrWeeklyOccurrence(
            timeOfDayMinutes: 8 * 60 + 30,
            repeatDays: const {},
            after: mon0800,
          ),
          DateTime(2026, 11, 23, 8, 30),
        );

        // 08:00 strictly after mon0800 advances to tomorrow
        expect(
          nextDailyOrWeeklyOccurrence(
            timeOfDayMinutes: 8 * 60,
            repeatDays: const {},
            after: mon0800,
          ),
          DateTime(2026, 11, 24, 8, 0),
        );

        // inclusive: true returns mon0800 itself
        expect(
          nextDailyOrWeeklyOccurrence(
            timeOfDayMinutes: 8 * 60,
            repeatDays: const {},
            after: mon0800,
            inclusive: true,
          ),
          mon0800,
        );
      },
    );

    test('skips non-matching weekdays and wraps across weekend', () {
      // Friday 2026-11-27 09:00 (weekday == 5)
      final fri0900 = DateTime(2026, 11, 27, 9, 0);
      expect(fri0900.weekday, DateTime.friday);

      // Weekday alarm at 06:30 Mon-Fri -> next is Monday 2026-11-30 06:30
      expect(
        nextDailyOrWeeklyOccurrence(
          timeOfDayMinutes: 6 * 60 + 30,
          repeatDays: const {1, 2, 3, 4, 5},
          after: fri0900,
        ),
        DateTime(2026, 11, 30, 6, 30),
      );
    });
  });

  group('mostRecentDailyOrWeeklyOccurrence', () {
    test(
      'handles midnight rollover by finding yesterday\'s late occurrence',
      () {
        // Tuesday 2026-11-24 00:05
        final tue0005 = DateTime(2026, 11, 24, 0, 5);
        expect(
          mostRecentDailyOrWeeklyOccurrence(
            timeOfDayMinutes: 23 * 60 + 50,
            repeatDays: const {},
            atOrBefore: tue0005,
          ),
          DateTime(2026, 11, 23, 23, 50),
        );
      },
    );

    test('finds previous matching weekday when today is not in repeatDays', () {
      // Sunday 2026-11-29 10:00 (weekday == 7)
      final sun1000 = DateTime(2026, 11, 29, 10, 0);
      expect(sun1000.weekday, DateTime.sunday);

      // Mon-Fri 07:00 -> most recent is Friday 2026-11-27 07:00
      expect(
        mostRecentDailyOrWeeklyOccurrence(
          timeOfDayMinutes: 7 * 60,
          repeatDays: const {1, 2, 3, 4, 5},
          atOrBefore: sun1000,
        ),
        DateTime(2026, 11, 27, 7, 0),
      );
    });
  });
}
