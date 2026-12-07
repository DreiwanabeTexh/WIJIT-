import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/ui/app/format.dart';

void main() {
  group('fmtTime', () {
    test('formats minutes of day as 12-hour time', () {
      expect(fmtTime(0), '12:00 AM');
      expect(fmtTime(420), '7:00 AM');
      expect(fmtTime(750), '12:30 PM');
      expect(fmtTime(1185), '7:45 PM');
    });
    test('wraps outside 0..1439', () {
      expect(fmtTime(1440 + 60), '1:00 AM');
      expect(fmtTime(-30), '11:30 PM');
    });
  });

  test('fmtClock has no AM/PM', () => expect(fmtClock(832), '1:52'));

  group('fmtDays (ISO weekdays 1=Mon..7=Sun)', () {
    test('named sets', () {
      expect(fmtDays({1, 2, 3, 4, 5, 6, 7}), 'Every day');
      expect(fmtDays({1, 2, 3, 4, 5}), 'Weekdays');
      expect(fmtDays({6, 7}), 'Weekends');
      expect(fmtDays({}), 'Once');
    });
    test('lists other days in Sun..Sat order', () {
      expect(fmtDays({2, 4}), 'Tue, Thu');
      expect(fmtDays({7, 1}), 'Sun, Mon');
      expect(fmtDays({3}), 'Wed');
    });
  });

  group('interval labels', () {
    test('minutes to chip', () {
      expect(intervalChip(60), '1h');
      expect(intervalChip(45), '45m');
      expect(intervalChip(120), '2h');
    });
    test('chip to minutes', () {
      expect(chipMinutes('1h'), 60);
      expect(chipMinutes('45m'), 45);
      expect(chipMinutes('3h'), 180);
    });
  });

  test('relativeDay', () {
    final now = DateTime(2026, 12, 8, 14);
    expect(relativeDay(DateTime(2026, 12, 8, 9), now), 'Today');
    expect(relativeDay(DateTime(2026, 12, 7, 22), now), 'Yesterday');
    expect(relativeDay(DateTime(2026, 12, 5), now), 'Sat');
    expect(relativeDay(DateTime(2026, 11, 2), now), 'Nov 2');
  });

  test('agoLabel', () {
    final now = DateTime(2026, 12, 8, 14);
    expect(
      agoLabel(now.subtract(const Duration(minutes: 5)), now),
      '5 min ago',
    );
    expect(
      agoLabel(now.subtract(const Duration(seconds: 10)), now),
      '1 min ago',
    );
    expect(agoLabel(now.subtract(const Duration(hours: 3)), now), '3h ago');
  });
}
