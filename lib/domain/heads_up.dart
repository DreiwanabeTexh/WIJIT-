import 'ojo_chat.dart';

/// What OJO can give a heads-up about (D48).
enum HeadsUpKind { event, birthday, med, alarm }

/// How long before a dose OJO gives the heads-up (D48).
const medLead = Duration(hours: 1);

/// How long before an alarm OJO gives the heads-up (D48).
const alarmLead = Duration(minutes: 30);

/// An all-day event or birthday is a "today" heads-up from 9:00 to 21:00 (D48).
const allDayFromHour = 9;
const allDayUntilHour = 21;

/// One heads-up OJO may give: about [title] at [at], open from [from] up to,
/// not including, [until]. [key] names this one occurrence, so it is said once.
class HeadsUp {
  const HeadsUp({
    required this.key,
    required this.kind,
    required this.title,
    required this.at,
    required this.from,
    required this.until,
    this.allDay = false,
  });

  final String key;
  final HeadsUpKind kind;
  final String title;
  final DateTime at;
  final DateTime from;
  final DateTime until;

  /// A whole-day event or birthday: OJO says "Today", not "in 30 min".
  final bool allDay;

  bool isOpenAt(DateTime now) => !now.isBefore(from) && now.isBefore(until);

  @override
  String toString() => 'HeadsUp($key)';
}

/// Where the brain finds the heads-ups open right now (Dev 3's data feeds it).
abstract interface class HeadsUpSource {
  /// The heads-ups open at [now], soonest first.
  Future<List<HeadsUp>> openAt(DateTime now);
}

/// No heads-ups at all: the brain's default.
class NoHeadsUps implements HeadsUpSource {
  const NoHeadsUps();
  @override
  Future<List<HeadsUp>> openAt(DateTime now) async => const [];
}

/// What OJO says for [headsUp] at [now] (D48).
OjoChat headsUpChat(HeadsUp headsUp, DateTime now) {
  final title = _short(headsUp.title);
  final birthday = headsUp.kind == HeadsUpKind.birthday;
  if (headsUp.allDay) {
    return OjoChat(
      kind: ChatKind.headsUp,
      text: birthday ? 'Today: $title! 🎂' : 'Today: $title 📅',
    );
  }
  final mark = switch (headsUp.kind) {
    HeadsUpKind.event => '📅',
    HeadsUpKind.birthday => '🎂',
    HeadsUpKind.med => '💊',
    HeadsUpKind.alarm => '⏰',
  };
  return OjoChat(
    kind: ChatKind.headsUp,
    text: '$title in ${_timeLeft(headsUp.at.difference(now))} $mark',
  );
}

/// At most 23 runes, so the bubble stays short.
String _short(String title) {
  final runes = title.trim().runes.toList();
  if (runes.length <= 23) return title.trim();
  return '${String.fromCharCodes(runes.take(22)).trimRight()}…';
}

/// "1 h", "1 h 15 min", "30 min" or "a minute", rounded to 5 minutes from 5 up.
String _timeLeft(Duration left) {
  var minutes = (left.inSeconds / 60).ceil();
  if (minutes <= 2) return 'a minute';
  minutes = ((minutes + 2) ~/ 5) * 5;
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}
