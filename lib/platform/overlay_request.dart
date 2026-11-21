/// Which bottom corner OJO peeks from. Pure Dart (constitution II).
enum OverlayCorner { bottomLeft, bottomRight }

/// What to show in the overlay. The real overlay behaviour is spec 005.
class OverlayRequest {
  const OverlayRequest({
    required this.pose,
    required this.text,
    required this.actionLabel,
    required this.corner,
  });

  final String pose;
  final String text;
  final String actionLabel;
  final OverlayCorner corner;

  Map<String, Object?> toMap() => {
        'pose': pose,
        'text': text,
        'actionLabel': actionLabel,
        'corner': corner.name,
      };

  @override
  bool operator ==(Object other) =>
      other is OverlayRequest &&
      other.pose == pose &&
      other.text == text &&
      other.actionLabel == actionLabel &&
      other.corner == corner;

  @override
  int get hashCode => Object.hash(pose, text, actionLabel, corner);

  @override
  String toString() =>
      'OverlayRequest(pose: $pose, text: $text, actionLabel: $actionLabel, '
      'corner: $corner)';
}
