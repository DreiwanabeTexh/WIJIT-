import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/deferred_queue_rules.dart';

import 'test_reminders.dart';

void main() {
  group('how long a held nudge stays valid (FR-001, D7, D23)', () {
    test(
      'water (every 60 min) held at 10:05 expires at 11:05, when the next is due',
      () {
        expect(
          heldExpiry(
            reminder: reminder(),
            scheduledFor: at(10),
            heldAt: at(10, 5),
          ),
          at(11, 5),
        );
      },
    );

    test('stretch (every 45 min) expires 45 min after it was held', () {
      final stretch = reminder(kind: ReminderKind.stretch, interval: 45);
      expect(
        heldExpiry(reminder: stretch, scheduledFor: at(10), heldAt: at(10)),
        at(10, 45),
      );
    });

    test('an interval custom reminder works like water', () {
      final custom = reminder(kind: ReminderKind.custom, interval: 30);
      expect(
        heldExpiry(reminder: custom, scheduledFor: at(10), heldAt: at(10)),
        at(10, 30),
      );
    });

    test('bedtime expires 2 h after it was due, even if held later', () {
      final bedtime = reminder(
        kind: ReminderKind.bedtime,
        type: ReminderScheduleType.dailyTime,
        time: 23 * 60,
      );
      expect(
        heldExpiry(reminder: bedtime, scheduledFor: at(23), heldAt: at(23, 30)),
        at(1, 0, 1),
      );
    });

    test('a timed custom reminder expires 2 h after it was due (D23)', () {
      final custom = reminder(
        kind: ReminderKind.custom,
        type: ReminderScheduleType.oneOff,
        oneOffAt: at(15),
      );
      expect(
        heldExpiry(reminder: custom, scheduledFor: at(15), heldAt: at(15)),
        at(17),
      );
    });

    test('screen time is never queued', () {
      expect(
        heldExpiry(
          reminder: reminder(kind: ReminderKind.screenTime),
          scheduledFor: at(10),
          heldAt: at(10),
        ),
        isNull,
      );
    });

    test('already stale when held: not queued', () {
      final bedtime = reminder(
        kind: ReminderKind.bedtime,
        type: ReminderScheduleType.dailyTime,
        time: 23 * 60,
      );
      expect(
        heldExpiry(
          reminder: bedtime,
          scheduledFor: at(23),
          heldAt: at(1, 0, 1),
        ),
        isNull,
      );
    });
  });
}
