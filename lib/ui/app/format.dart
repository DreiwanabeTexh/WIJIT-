/// Small display helpers shared by the screens (ported from the design's `data.ts`).
library;

int _wrap(int min) => (min % 1440 + 1440) % 1440;

/// 420 -> "7:00 AM".
String fmtTime(int minutes) {
  final m = _wrap(minutes);
  final h = m ~/ 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${(m % 60).toString().padLeft(2, '0')} ${h >= 12 ? 'PM' : 'AM'}';
}

/// 832 -> "1:52" (status-bar style, no AM/PM).
String fmtClock(int minutes) {
  final m = _wrap(minutes);
  final h = m ~/ 60;
  return '${h % 12 == 0 ? 12 : h % 12}:${(m % 60).toString().padLeft(2, '0')}';
}

int minutesOf(DateTime t) => t.hour * 60 + t.minute;

/// Sunday-first order used by the day pickers, as ISO weekdays.
const daysSunFirst = [7, 1, 2, 3, 4, 5, 6];
const dayLetters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
const _dayShort = {
  1: 'Mon',
  2: 'Tue',
  3: 'Wed',
  4: 'Thu',
  5: 'Fri',
  6: 'Sat',
  7: 'Sun',
};

/// ISO weekday set -> "Every day" / "Weekdays" / "Weekends" / "Once" / "Tue, Thu".
String fmtDays(Set<int> days) {
  if (days.isEmpty) return 'Once';
  if (days.length == 7) return 'Every day';
  if (days.length == 5 && days.containsAll(const {1, 2, 3, 4, 5})) {
    return 'Weekdays';
  }
  if (days.length == 2 && days.containsAll(const {6, 7})) return 'Weekends';
  return [
    for (final d in daysSunFirst)
      if (days.contains(d)) _dayShort[d]!,
  ].join(', ');
}

/// 60 -> "1h", 45 -> "45m".
String intervalChip(int minutes) =>
    minutes % 60 == 0 ? '${minutes ~/ 60}h' : '${minutes}m';

/// "1h" -> 60, "45m" -> 45.
int chipMinutes(String chip) {
  final n = int.parse(chip.substring(0, chip.length - 1));
  return chip.endsWith('h') ? n * 60 : n;
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

/// "Today", "Yesterday", a weekday within the last week, else "Nov 2".
String relativeDay(DateTime t, DateTime now) {
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return _dayShort[t.weekday]!;
  return fmtDate(t);
}

/// "5 min ago" under an hour, else "3h ago".
String agoLabel(DateTime t, DateTime now) {
  final mins = now.difference(t).inMinutes;
  if (mins < 60) return '${mins < 1 ? 1 : mins} min ago';
  return '${(mins / 60).round()}h ago';
}
