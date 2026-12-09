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

  OverlayRequest copyWith({int? retractSeconds}) => OverlayRequest(
    pose: pose,
    text: text,
    actionLabel: actionLabel,
    corner: corner,
    retractSeconds: retractSeconds ?? this.retractSeconds,
    prop: prop,
  );

  Map<String, Object?> toMap() => {
    'pose': pose,
    'text': text,
    'actionLabel': actionLabel,
    'corner': corner.name,
    if (retractSeconds != null) 'retractSeconds': retractSeconds,
    if (prop != null) 'prop': prop,
  };

  @override
  bool operator ==(Object other) =>
      other is OverlayRequest &&
      other.pose == pose &&
      other.text == text &&
      other.actionLabel == actionLabel &&
      other.corner == corner &&
      other.retractSeconds == retractSeconds &&
      other.prop == prop;

  @override
  int get hashCode =>
      Object.hash(pose, text, actionLabel, corner, retractSeconds, prop);

  @override
  String toString() =>
      'OverlayRequest(pose: $pose, text: $text, actionLabel: $actionLabel, '
      'corner: $corner, retractSeconds: $retractSeconds, prop: $prop)';
}
