import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/context_snapshot.dart';

void main() {
  group('ContextSnapshot', () {
    test('unavailable() has every fact unknown (null), not "not busy"', () {
      const s = ContextSnapshot.unavailable();
      expect(s.foregroundPackage, isNull);
      expect(s.isGameLikely, isNull);
      expect(s.isFullscreenLandscapeVideo, isNull);
      expect(s.isInCall, isNull);
      expect(s.isDnd, isNull);
    });

    test('has value equality', () {
      const a = ContextSnapshot(
        foregroundPackage: 'com.game',
        isGameLikely: true,
        isFullscreenLandscapeVideo: false,
        isInCall: false,
        isDnd: false,
      );
      const b = ContextSnapshot(
        foregroundPackage: 'com.game',
        isGameLikely: true,
        isFullscreenLandscapeVideo: false,
        isInCall: false,
        isDnd: false,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const ContextSnapshot.unavailable()));
    });

    test('toMap/fromMap round-trip keeps null as null', () {
      const s = ContextSnapshot(
        foregroundPackage: null,
        isGameLikely: null,
        isFullscreenLandscapeVideo: false,
        isInCall: true,
        isDnd: false,
      );
      final back = ContextSnapshot.fromMap(s.toMap());
      expect(back, s);
      expect(back.isGameLikely, isNull);
      expect(back.isFullscreenLandscapeVideo, isFalse);
    });

    test('fromMap reads a missing key as unavailable', () {
      final s = ContextSnapshot.fromMap({'isDnd': true});
      expect(s.isDnd, isTrue);
      expect(s.foregroundPackage, isNull);
      expect(s.isInCall, isNull);
    });
  });
}
