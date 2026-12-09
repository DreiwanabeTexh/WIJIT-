/// One reading of what the phone is doing. Pure Dart: no Flutter imports, so
/// `lib/domain/` may use it (constitution II).
///
/// Every fact is nullable: `null` means "could not be determined" and is never
/// the same as `false` ("determined: not busy"). The gate only reports facts;
/// deciding what counts as busy belongs to the suppression policy.
class ContextSnapshot {
  const ContextSnapshot({
    required this.foregroundPackage,
    required this.isGameLikely,
    required this.isFullscreenLandscapeVideo,
    required this.isInCall,
    required this.isDnd,
    this.screenOnSince,
    this.screenOnToday,
  });

  /// Every fact unknown.
  const ContextSnapshot.unavailable()
    : foregroundPackage = null,
      isGameLikely = null,
      isFullscreenLandscapeVideo = null,
      isInCall = null,
      isDnd = null,
      screenOnSince = null,
      screenOnToday = null;

  factory ContextSnapshot.fromMap(Map<Object?, Object?> map) {
    return ContextSnapshot(
      foregroundPackage: _string(map['foregroundPackage']),
      isGameLikely: _bool(map['isGameLikely']),
      isFullscreenLandscapeVideo: _bool(map['isFullscreenLandscapeVideo']),
      isInCall: _bool(map['isInCall']),
      isDnd: _bool(map['isDnd']),
      screenOnSince: _time(map['screenOnSinceMs']),
      screenOnToday: _duration(map['screenOnTodayMs']),
    );
  }

  final String? foregroundPackage;
  final bool? isGameLikely;
  final bool? isFullscreenLandscapeVideo;
  final bool? isInCall;
  final bool? isDnd;

  /// When the current unbroken phone use began: the last unlock (or screen-on on
  /// a phone without a lock screen) since the screen was last off. Null when the
  /// screen is off, usage access is missing, Android is older than 9, or the
  /// session started more than 24 h ago. Used for the screen-time nudge (D6);
  /// the minutes are worked out in Dart, never stored.
  final DateTime? screenOnSince;

  /// How long the screen was on (unlocked) since local midnight, for OJO's
  /// screen-time facts (spec 014). Null when unknown. Used in memory only.
  final Duration? screenOnToday;

  Map<String, Object?> toMap() => {
    'foregroundPackage': foregroundPackage,
    'isGameLikely': isGameLikely,
    'isFullscreenLandscapeVideo': isFullscreenLandscapeVideo,
    'isInCall': isInCall,
    'isDnd': isDnd,
    'screenOnSinceMs': screenOnSince?.millisecondsSinceEpoch,
    'screenOnTodayMs': screenOnToday?.inMilliseconds,
  };

  static String? _string(Object? v) => v is String ? v : null;
  static bool? _bool(Object? v) => v is bool ? v : null;
  static Duration? _duration(Object? v) =>
      v is int ? Duration(milliseconds: v) : null;
  static DateTime? _time(Object? v) =>
      v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null;

  @override
  bool operator ==(Object other) =>
      other is ContextSnapshot &&
      other.foregroundPackage == foregroundPackage &&
      other.isGameLikely == isGameLikely &&
      other.isFullscreenLandscapeVideo == isFullscreenLandscapeVideo &&
      other.isInCall == isInCall &&
      other.isDnd == isDnd &&
      other.screenOnSince == screenOnSince &&
      other.screenOnToday == screenOnToday;

  @override
  int get hashCode => Object.hash(
    foregroundPackage,
    isGameLikely,
    isFullscreenLandscapeVideo,
    isInCall,
    isDnd,
    screenOnSince,
    screenOnToday,
  );

  @override
  String toString() =>
      'ContextSnapshot(foregroundPackage: $foregroundPackage, '
      'isGameLikely: $isGameLikely, '
      'isFullscreenLandscapeVideo: $isFullscreenLandscapeVideo, '
      'isInCall: $isInCall, isDnd: $isDnd, '
      'screenOnSince: $screenOnSince, screenOnToday: $screenOnToday)';
}
