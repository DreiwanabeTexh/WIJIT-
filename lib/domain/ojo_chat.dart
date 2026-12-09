import 'dart:math';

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
    ChatKind.wellbeing || ChatKind.motivation => 'happy',
    ChatKind.joke => 'peek',
    ChatKind.oneLiner || ChatKind.movie || ChatKind.screenStat => 'talk',
  };

  String? get prop => kind == ChatKind.screenStat ? 'phone' : null;

  String? get emote => switch (kind) {
    ChatKind.wellbeing => 'heart',
    ChatKind.motivation => 'sparkles',
    ChatKind.oneLiner => 'laugh',
    ChatKind.movie => 'star',
    ChatKind.joke || ChatKind.screenStat => null,
  };

  String get button => switch (kind) {
    ChatKind.wellbeing => 'Thanks 💛',
    ChatKind.motivation => "Let's go!",
    ChatKind.joke => punchline == null ? 'Haha' : 'Why?',
    ChatKind.oneLiner => 'Haha',
    ChatKind.movie => 'Nice!',
    ChatKind.screenStat => 'Okay!',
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

/// "1h 20m", "45m", "2h" (AC5).
String formatDuration(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60;
  if (h == 0) return '${m}m';
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

/// Picks OJO's next chat (AC3-AC5).
///
/// SKELETON: picks uniformly from every pool. Task B2 replaces the body with
/// the time-of-day weights, the night window, no-repeats and screen facts,
/// keeping this signature (the UI's "Try a chat" calls it with `anyTime`).
class ChatPicker {
  ChatPicker(this._random);

  final Random _random;

  /// The next chat at [now], or null when OJO should not chat (22:00-07:00,
  /// unless [anyTime]).
  OjoChat? pick(
    DateTime now, {
    DateTime? screenOnSince,
    Duration? screenOnToday,
    bool anyTime = false,
  }) {
    const pools = {
      ChatKind.wellbeing: wellbeingLines,
      ChatKind.motivation: motivationLines,
      ChatKind.joke: jokeLines,
      ChatKind.oneLiner: oneLinerLines,
      ChatKind.movie: movieLines,
    };
    final kind = pools.keys.elementAt(_random.nextInt(pools.length));
    final pool = pools[kind]!;
    final line = pool[_random.nextInt(pool.length)];
    return OjoChat(kind: kind, text: line.text, punchline: line.punchline);
  }
}
