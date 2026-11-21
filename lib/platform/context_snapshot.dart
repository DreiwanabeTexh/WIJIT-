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
  });

  /// Every fact unknown.
  const ContextSnapshot.unavailable()
      : foregroundPackage = null,
        isGameLikely = null,
        isFullscreenLandscapeVideo = null,
        isInCall = null,
        isDnd = null;

  factory ContextSnapshot.fromMap(Map<Object?, Object?> map) {
    return ContextSnapshot(
      foregroundPackage: _string(map['foregroundPackage']),
      isGameLikely: _bool(map['isGameLikely']),
      isFullscreenLandscapeVideo: _bool(map['isFullscreenLandscapeVideo']),
      isInCall: _bool(map['isInCall']),
      isDnd: _bool(map['isDnd']),
    );
  }

  final String? foregroundPackage;
  final bool? isGameLikely;
  final bool? isFullscreenLandscapeVideo;
  final bool? isInCall;
  final bool? isDnd;

  Map<String, Object?> toMap() => {
        'foregroundPackage': foregroundPackage,
        'isGameLikely': isGameLikely,
        'isFullscreenLandscapeVideo': isFullscreenLandscapeVideo,
        'isInCall': isInCall,
        'isDnd': isDnd,
      };

  static String? _string(Object? v) => v is String ? v : null;
  static bool? _bool(Object? v) => v is bool ? v : null;

  @override
  bool operator ==(Object other) =>
      other is ContextSnapshot &&
      other.foregroundPackage == foregroundPackage &&
      other.isGameLikely == isGameLikely &&
      other.isFullscreenLandscapeVideo == isFullscreenLandscapeVideo &&
      other.isInCall == isInCall &&
      other.isDnd == isDnd;

  @override
  int get hashCode => Object.hash(
        foregroundPackage,
        isGameLikely,
        isFullscreenLandscapeVideo,
        isInCall,
        isDnd,
      );

  @override
  String toString() =>
      'ContextSnapshot(foregroundPackage: $foregroundPackage, '
      'isGameLikely: $isGameLikely, '
      'isFullscreenLandscapeVideo: $isFullscreenLandscapeVideo, '
      'isInCall: $isInCall, isDnd: $isDnd)';
}
