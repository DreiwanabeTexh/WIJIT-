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

    group('screenOnSince (D6: unbroken phone use)', () {
      test('is unknown (null) unless the gate reports it', () {
        expect(const ContextSnapshot.unavailable().screenOnSince, isNull);
        const s = ContextSnapshot(
          foregroundPackage: null,
          isGameLikely: null,
          isFullscreenLandscapeVideo: null,
          isInCall: null,
          isDnd: null,
        );
        expect(s.screenOnSince, isNull);
      });

      test('fromMap reads epoch milliseconds as a local DateTime', () {
        final at = DateTime(2026, 12, 8, 9, 15);
        final s = ContextSnapshot.fromMap({
          'screenOnSinceMs': at.millisecondsSinceEpoch,
        });
        expect(s.screenOnSince, at);
      });

      test('fromMap treats a missing or malformed value as unknown', () {
        expect(ContextSnapshot.fromMap({}).screenOnSince, isNull);
        expect(
          ContextSnapshot.fromMap({'screenOnSinceMs': 'soon'}).screenOnSince,
          isNull,
        );
      });

      test('round-trips and takes part in equality', () {
        final s = ContextSnapshot(
          foregroundPackage: 'com.app',
          isGameLikely: false,
          isFullscreenLandscapeVideo: false,
          isInCall: false,
          isDnd: false,
          screenOnSince: DateTime(2026, 12, 8, 9),
        );
        expect(ContextSnapshot.fromMap(s.toMap()), s);
        expect(
          s,
          isNot(
            ContextSnapshot(
              foregroundPackage: 'com.app',
              isGameLikely: false,
              isFullscreenLandscapeVideo: false,
              isInCall: false,
              isDnd: false,
              screenOnSince: DateTime(2026, 12, 8, 10),
            ),
          ),
        );
      });
    });
    group('screenOnToday (spec 014: the screen-on total today)', () {
      test('reads milliseconds as a Duration and round-trips', () {
        final s = ContextSnapshot.fromMap({'screenOnTodayMs': 5400000});
        expect(s.screenOnToday, const Duration(minutes: 90));
        expect(ContextSnapshot.fromMap(s.toMap()), s);
        expect(s, isNot(const ContextSnapshot.unavailable()));
      });

      test('is unknown when missing or malformed', () {
        expect(ContextSnapshot.fromMap(const {}).screenOnToday, isNull);
        expect(
          ContextSnapshot.fromMap({'screenOnTodayMs': 'lots'}).screenOnToday,
          isNull,
        );
        expect(const ContextSnapshot.unavailable().screenOnToday, isNull);
      });
    });
  });
}
