/// What happened to a bubble that was shown. Pure Dart (constitution II).
enum OverlayEvent {
  /// The user tapped the bubble's action button; the bubble is already gone.
  actionTapped,

  /// Nobody touched the bubble and it left on its own after the retract time.
  retracted,
}
