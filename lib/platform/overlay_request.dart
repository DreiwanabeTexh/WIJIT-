/// Which bottom corner OJO peeks from. Pure Dart (constitution II).
enum OverlayCorner { bottomLeft, bottomRight }

/// What to show in the overlay. The real overlay behaviour is spec 005.
class OverlayRequest {
  const OverlayRequest({
    required this.pose,
    required this.text,
    required this.actionLabel,
    required this.corner,
    this.retractSeconds,
    this.prop,
    this.emote,
    this.reveal,
    this.revealLabel,
    this.revealEmote,
    this.stage,
  });

  final String pose;
  final String text;
  final String actionLabel;
  final OverlayCorner corner;

  /// How long this bubble stays before it leaves by itself (the user's
  /// auto-retract setting). Native clamps it to 8-12 s; null means its default.
  final int? retractSeconds;

  /// What OJO holds up in the peek ('cup', 'phone'), or null for nothing. The
  /// overlay ignores names it does not know.
  final String? prop;

  /// A little emoji OJO pops out ('heart', 'sparkles', 'star', 'laugh'), or
  /// null. The overlay ignores names it does not know (spec 014).
  final String? emote;

  /// A two-beat chat (spec 014): the first tap swaps the bubble to [reveal]
  /// with [revealLabel] and [revealEmote] instead of closing it. Null: one beat.
  final String? reveal, revealLabel, revealEmote;

  /// Where and how OJO shows up (spec 015): 'corner' (or null, today's peek),
  /// 'edge', 'top', 'bottom', 'sneak', 'walk', 'run', 'trip'. Native sizes
  /// and places the window for it; unknown names are a corner peek.
  final String? stage;

  OverlayRequest copyWith({int? retractSeconds, String? stage}) =>
      OverlayRequest(
        pose: pose,
        text: text,
        actionLabel: actionLabel,
        corner: corner,
        retractSeconds: retractSeconds ?? this.retractSeconds,
        prop: prop,
        emote: emote,
        reveal: reveal,
        revealLabel: revealLabel,
        revealEmote: revealEmote,
        stage: stage ?? this.stage,
      );

  Map<String, Object?> toMap() => {
    'pose': pose,
    'text': text,
    'actionLabel': actionLabel,
    'corner': corner.name,
    if (retractSeconds != null) 'retractSeconds': retractSeconds,
    if (prop != null) 'prop': prop,
    if (emote != null) 'emote': emote,
    if (reveal != null) 'reveal': reveal,
    if (revealLabel != null) 'revealLabel': revealLabel,
    if (revealEmote != null) 'revealEmote': revealEmote,
    if (stage != null) 'stage': stage,
  };

  @override
  bool operator ==(Object other) =>
      other is OverlayRequest &&
      other.pose == pose &&
      other.text == text &&
      other.actionLabel == actionLabel &&
      other.corner == corner &&
      other.retractSeconds == retractSeconds &&
      other.prop == prop &&
      other.emote == emote &&
      other.reveal == reveal &&
      other.revealLabel == revealLabel &&
      other.revealEmote == revealEmote &&
      other.stage == stage;

  @override
  int get hashCode => Object.hash(
    pose,
    text,
    actionLabel,
    corner,
    retractSeconds,
    prop,
    emote,
    reveal,
    revealLabel,
    revealEmote,
    stage,
  );

  @override
  String toString() =>
      'OverlayRequest(pose: $pose, text: $text, actionLabel: $actionLabel, '
      'corner: $corner, retractSeconds: $retractSeconds, prop: $prop, '
      'emote: $emote, reveal: $reveal, stage: $stage)';
}
