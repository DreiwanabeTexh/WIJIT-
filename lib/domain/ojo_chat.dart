import 'dart:math';

import '../data/models/reminder.dart';
import '../platform/overlay_request.dart';
import 'ojo_chat_lines.dart';

export 'ojo_chat_lines.dart' show ChatKind, ChatLine;

/// One chat, ready to show (spec 014, AC6).
class OjoChat {
  const OjoChat({required this.kind, required this.text, this.punchline});

  final ChatKind kind;
  final String text;

  /// Set for a two-beat joke: shown after the first tap.
  final String? punchline;

  /// Overlay pose key.
  String get pose => switch (kind) {
    ChatKind.wellbeing || ChatKind.motivation || ChatKind.season => 'happy',
    ChatKind.joke => 'peek',
    ChatKind.oneLiner ||
    ChatKind.movie ||
    ChatKind.screenStat ||
    ChatKind.headsUp => 'talk',
  };

  String? get prop => kind == ChatKind.screenStat ? 'phone' : null;

  String? get emote => switch (kind) {
    ChatKind.wellbeing => 'heart',
    ChatKind.motivation || ChatKind.season => 'sparkles',
    ChatKind.oneLiner => 'laugh',
    ChatKind.movie => 'star',
    ChatKind.joke || ChatKind.screenStat || ChatKind.headsUp => null,
  };

  String get button => switch (kind) {
    ChatKind.wellbeing => 'Thanks 💛',
    ChatKind.motivation => "Let's go!",
    ChatKind.joke => punchline == null ? 'Haha' : 'Why?',
    ChatKind.oneLiner => 'Haha',
    ChatKind.movie => 'Nice!',
    ChatKind.screenStat => 'Okay!',
    ChatKind.season => 'Merry! 🎄',
    ChatKind.headsUp => 'Got it!',
  };

  @override
  bool operator ==(Object other) =>
      other is OjoChat &&
      other.kind == kind &&
      other.text == text &&
      other.punchline == punchline;

  @override
  int get hashCode => Object.hash(kind, text, punchline);

  @override
  String toString() => 'OjoChat(${kind.name}: $text / $punchline)';
}

/// The overlay request for [chat] (AC6). The real brain and Settings'
/// "Try a chat" both use it, so they look the same.
OverlayRequest chatBubble(
  OjoChat chat,
  OverlayCorner corner, {
  int? retractSeconds,
}) {
  final punchline = chat.punchline;
  return OverlayRequest(
    pose: chat.pose,
    text: chat.text,
    actionLabel: chat.button,
    corner: corner,
    retractSeconds: retractSeconds,
    prop: chat.prop,
    emote: chat.emote,
    reveal: punchline,
    revealLabel: punchline == null ? null : 'Haha',
    revealEmote: punchline == null ? null : 'laugh',
  );
}

/// The nightly recap (D47): what the user did today, e.g. "Today: 6 sips,
/// 3 stretches 💛". Null when nothing counts, so OJO never guilt-trips.
OjoChat? recapChat(Map<ReminderKind, int> done) {
  String part(ReminderKind kind, String one, String many) {
    final n = done[kind] ?? 0;
    return n <= 0 ? '' : '$n ${n == 1 ? one : many}';
  }

  final parts = [
    part(ReminderKind.water, 'sip', 'sips'),
    part(ReminderKind.stretch, 'stretch', 'stretches'),
    part(ReminderKind.screenTime, 'break', 'breaks'),
  ].where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return null;
  final list = parts.join(', ');
  final cheer = 'Today: $list. Nice! 💛';
  return OjoChat(
    kind: ChatKind.wellbeing,
    text: switch ('Today: $list 💛') {
      _ when cheer.runes.length <= 30 => cheer,
      final plain when plain.runes.length <= 40 => plain,
      _ => '$list 💛',
    },
  );
}

/// "1h 20m", "45m", "2h" (AC5).
String formatDuration(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60;
  if (h == 0) return '${m}m';
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

/// Picks OJO's next chat (AC3-AC5). Keeps, in memory only, the last chats it
/// gave and when it last gave a screen fact.
class ChatPicker {
  ChatPicker(this._random);

  final Random _random;

  /// The lines (or fact templates) of the last [_noRepeat] chats, newest last.
  final _recent = <String>[];
  DateTime? _lastFact;

  static const _noRepeat = 20;
  static const _factChance = 0.4;
  static const _factGap = Duration(minutes: 90);
  static const _longStreak = Duration(minutes: 60);
  static const _longDay = Duration(hours: 3);
  static const _seasonChance = 0.35;
  static const _nameChance = 0.2;
  static const _longestName = 12;

  /// Dec 16 (the first Simbang Gabi) to Dec 25 (D46).
  static bool isChristmasSeason(DateTime t) =>
      t.month == 12 && t.day >= 16 && t.day <= 25;

  /// The first word of [name], or null when blank or too long for the bubble.
  static String? _firstName(String? name) {
    final first = name?.trim().split(RegExp(r'\s+')).first ?? '';
    if (first.isEmpty || first.runes.length > _longestName) return null;
    return first;
  }

  static const _pools = {
    ChatKind.wellbeing: wellbeingLines,
    ChatKind.motivation: motivationLines,
    ChatKind.joke: jokeLines,
    ChatKind.oneLiner: oneLinerLines,
    ChatKind.movie: movieLines,
  };

  /// Category weights (percent) in [_pools] order, by time of day (AC4).
  static const _morning = [25, 40, 15, 5, 15];
  static const _afternoon = [20, 15, 30, 15, 20];
  static const _evening = [40, 10, 20, 10, 20];

  /// No chats from 22:00 up to 07:00 (AC3).
  static bool isQuietHour(DateTime t) => t.hour >= 22 || t.hour < 7;

  /// The next chat at [now], or null when OJO should not chat (22:00-07:00,
  /// unless [anyTime]).
  OjoChat? pick(
    DateTime now, {
    DateTime? screenOnSince,
    Duration? screenOnToday,
    bool anyTime = false,
    String? name,
  }) {
    if (!anyTime && isQuietHour(now)) return null;
    final streak = screenOnSince == null ? null : now.difference(screenOnSince);
    final fact = _fact(now, streak, screenOnToday);
    if (fact != null) return fact;
    if (isChristmasSeason(now) && _random.nextDouble() < _seasonChance) {
      return OjoChat(
        kind: ChatKind.season,
        text: _fresh([for (final l in christmasLines) l.text]),
      );
    }
    final first = _firstName(name);
    if (first != null && _random.nextDouble() < _nameChance) {
      return OjoChat(
        kind: ChatKind.wellbeing,
        text: _fresh(namedLines).replaceAll('{name}', first),
      );
    }

    final weights = switch (now.hour) {
      >= 7 && < 12 => _morning,
      >= 12 && < 18 => _afternoon,
      _ => _evening,
    };
    var roll = _random.nextInt(100);
    var i = 0;
    while (roll >= weights[i]) {
      roll -= weights[i++];
    }
    final kind = _pools.keys.elementAt(i);
    final pool = _pools[kind]!;
    final text = _fresh([for (final l in pool) l.text]);
    final line = pool.firstWhere((l) => l.text == text);
    return OjoChat(kind: kind, text: line.text, punchline: line.punchline);
  }

  /// A screen fact (AC5), or null when none is due or the dice say no.
  OjoChat? _fact(DateTime now, Duration? streak, Duration? today) {
    final long = streak != null && streak >= _longStreak;
    if (!long && (today == null || today < _longDay)) return null;
    final last = _lastFact;
    if (last != null && now.difference(last) < _factGap) return null;
    if (_random.nextDouble() >= _factChance) return null;
    _lastFact = now;
    final template = _fresh(long ? screenStreakLines : screenTodayLines);
    final t = formatDuration(long ? streak : today!);
    return OjoChat(
      kind: ChatKind.screenStat,
      text: template.replaceAll('{t}', t),
    );
  }

  /// A random line of [pool] not among the recent chats; when the pool ran
  /// out, the one shown longest ago. Remembers the choice.
  String _fresh(List<String> pool) {
    final fresh = [
      for (final l in pool)
        if (!_recent.contains(l)) l,
    ];
    final line = fresh.isNotEmpty
        ? fresh[_random.nextInt(fresh.length)]
        : _recent.firstWhere(pool.contains);
    _recent
      ..remove(line)
      ..add(line);
    if (_recent.length > _noRepeat) _recent.removeAt(0);
    return line;
  }
}
