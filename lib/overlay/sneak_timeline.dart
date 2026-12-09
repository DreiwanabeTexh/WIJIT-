/// The sneaky peek's hide-and-seek (spec 015, pure maths, no widgets).
///
/// At the *opposite* bottom corner OJO slowly peeks (only his ears and eyes,
/// 1.2 s) and ducks (0.4 s); at the edge on the user's side he peeks (eyes
/// only, 1.0 s) and ducks (0.4 s); then, at [peekStart], the normal corner peek
/// starts in the user's corner (a `PeekTimeline` starting there) with whatever
/// time is left. A tap during the hide-and-seek jumps to that peek at once
/// ([peekAt]). The overlay moves its window between the spots.
library;

import 'package:flutter/animation.dart';

/// Where the sneaky OJO is.
enum SneakSpot { opposite, edge, peek }

class SneakTimeline {
  const SneakTimeline({this.peekStart = hideEnd});

  static const _firstPeek = 1200, _duck = 400, _secondPeek = 1000;
  static const _edgeFrom = _firstPeek + _duck;

  /// When the hide-and-seek is over and the real peek starts (3.0 s; the
  /// bubble follows 0.4 s later).
  static const hideEnd = Duration(
    milliseconds: _edgeFrom + _secondPeek + _duck,
  );

  /// When the real peek starts: [hideEnd], or earlier after a tap.
  final Duration peekStart;

  /// The same hide-and-seek with the peek starting at [tap], if that is
  /// sooner.
  SneakTimeline peekAt(Duration tap) =>
      tap < peekStart ? SneakTimeline(peekStart: tap) : this;

  SneakSpot spotAt(Duration t) {
    if (t >= peekStart) return SneakSpot.peek;
    return t.inMilliseconds < _edgeFrom ? SneakSpot.opposite : SneakSpot.edge;
  }

  static double _span(int t, int from, int length) =>
      ((t - from) / length).clamp(0.0, 1.0);

  /// How far he peeks out in the current hop: 0 hidden, 1 as far as that
  /// hop goes (the overlay maps it to ears-and-eyes or eyes only). The first
  /// peek creeps out slowly (0.8 s), the second quicker (0.5 s); each duck
  /// takes 0.4 s.
  double riseAt(Duration time) {
    if (spotAt(time) == SneakSpot.peek) return 0;
    final t = time.inMilliseconds;
    final (from, length, rise) = t < _edgeFrom
        ? (0, _firstPeek, 800)
        : (_edgeFrom, _secondPeek, 500);
    final out = Curves.easeOut.transform(_span(t, from, rise));
    final duck = Curves.easeIn.transform(_span(t, from + length, _duck));
    return out * (1 - duck);
  }
}
