import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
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

  group('which held nudge comes back (FR-004, D8, D11, D12)', () {
    // reminder id -> kind: 1 water, 2 stretch, 3 bedtime, 4 custom
    const kindOf = {
      1: ReminderKind.water,
      2: ReminderKind.stretch,
      3: ReminderKind.bedtime,
      4: ReminderKind.custom,
    };
    var nextId = 1;
    DeferredNudge held(int reminderId, DateTime queuedAt) => DeferredNudge(
      id: nextId++,
      reminderId: reminderId,
      title: kindOf[reminderId]!.name,
      reason: SuppressionReason.game,
      queuedAt: queuedAt,
    );

    test('nothing held: nothing comes back', () {
      expect(pickResurface(const [], kindOf), isNull);
    });

    test('water beats stretch, bedtime and custom, even when older', () {
      final water = held(1, at(10));
      final pending = [
        held(4, at(10, 30)),
        held(3, at(10, 20)),
        held(2, at(10, 10)),
        water,
      ];
      expect(pickResurface(pending, kindOf), same(water));
    });

    test('stretch beats bedtime, bedtime beats custom', () {
      final stretch = held(2, at(10));
      expect(pickResurface([held(3, at(10)), stretch], kindOf), same(stretch));
      final bedtime = held(3, at(10));
      expect(pickResurface([held(4, at(10)), bedtime], kindOf), same(bedtime));
    });

    test('within one kind the newest wins', () {
      final newer = held(1, at(11));
      expect(pickResurface([held(1, at(10)), newer], kindOf), same(newer));
    });

    test(
      'nudges queued before the last welcome-back stay listed but do not come back (D11)',
      () {
        final passedOver = held(2, at(10));
        final later = held(3, at(12));
        expect(
          pickResurface([passedOver], kindOf, queuedAfter: at(11)),
          isNull,
        );
        expect(
          pickResurface([passedOver, later], kindOf, queuedAfter: at(11)),
          same(later),
        );
      },
    );
  });
}
