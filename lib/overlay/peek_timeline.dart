/// The clock of one real peek (pure maths, no widgets): OJO slides in from the
/// screen corner, the bubble pops in from its tail, and later, on a tap or when
/// time runs out, the bubble shrinks into the tail and OJO slides back out.
///
/// Everything is a function of the time since the overlay started, so it is
/// unit tested without a clock. The same enter curves drive the Settings
/// preview, so it and the real peek cannot drift apart. The native side removes
/// the window at the retract deadline (8-12 s, constitution V), so the timeout
/// exit starts [exitLead] before it and is over [exitMargin] before it.
///
/// Enter (ms): OJO 0-650 (ease-out-back), bubble 400-700.
/// Exit (650 ms, from [exitStart]): bubble 0-220, OJO 200-650.
/// Tap: the exit starts at the tap, with a 280 ms hop on top; the app reports
/// the action when it ends, so a tap feels done in under 700 ms.
library;

import 'package:flutter/animation.dart';

import '../ui/theme/wj_theme.dart';

class PeekTimeline {
  PeekTimeline({
    Duration retract = defaultRetract,
    this.tappedAt,
    this.start = Duration.zero,
  }) : retract = retract < minRetract
           ? minRetract
           : (retract > maxRetract ? maxRetract : retract);

  static const defaultRetract = Duration(seconds: 10);
  static const minRetract = Duration(seconds: 8);
  static const maxRetract = Duration(seconds: 12);

  /// The timeout exit starts this long before the retract deadline...
  static const exitLead = Duration(milliseconds: 850);

  /// ...takes this long (a tap's exit too)...
  static const exitLength = Duration(milliseconds: 650);

  /// ...so OJO is gone this long before the window is removed (room for the
  /// overlay engine's own start-up).
  static const exitMargin = Duration(milliseconds: 200);

  /// A tap plays this happy hop at the start of its exit.
  static const hopLength = Duration(milliseconds: 280);

  static const _ojoInMs = 650;
  static const _bubbleInFrom = 400, _bubbleInMs = 300;
  static const _bubbleOutMs = 220, _ojoOutFrom = 200;
  static const _fadeMs = 200;

  /// When the enter is over and nothing moves until the exit.
  static const enterEnd = Duration(milliseconds: _bubbleInFrom + _bubbleInMs);

  /// How long native keeps the window (clamped to 8-12 s).
  final Duration retract;

  /// When the user tapped the action, if they did.
  final Duration? tappedAt;

  /// When the enter starts (spec 015: the sneaky peek's hide-and-seek comes
  /// first). The timeout exit stays tied to [retract].
  final Duration start;

  int get _start => start.inMilliseconds;

  Duration get _timeoutExitStart => retract - exitLead;

  /// A tap that still has time for its exit before the timeout exit takes over.
  bool get hops => tappedAt != null && tappedAt! < _timeoutExitStart;

  Duration get exitStart => hops ? tappedAt! : _timeoutExitStart;
  Duration get exitEnd => exitStart + exitLength;

  /// When the app should tell native the action was tapped: once OJO has gone
  /// when he hopped, at once when the tap came too late for that. Null: no tap.
  Duration? get actionAt =>
      tappedAt == null ? null : (hops ? exitEnd : tappedAt);

  static double _span(Duration t, int from, int length) =>
      ((t.inMilliseconds - from) / length).clamp(0.0, 1.0);

  double _exitSpan(Duration t, int from, int length) =>
      _span(t, exitStart.inMilliseconds + from, length);

  /// Where OJO is on his way in from the corner: 0 = out of sight, 1 = in place.
  /// Overshoots 1 a little while he springs in.
  double ojoIn(Duration t) {
    final entering = WjCurves.peekIn.transform(_span(t, _start, _ojoInMs));
    final leaving = Curves.easeIn.transform(
      _exitSpan(t, _ojoOutFrom, exitLength.inMilliseconds - _ojoOutFrom),
    );
    return entering * (1 - leaving);
  }

  /// How open the bubble is: 0 = shrunk into its tail, 1 = open.
  double bubbleIn(Duration t) {
    final opening = WjCurves.pop.transform(
      _span(t, _start + _bubbleInFrom, _bubbleInMs),
    );
    final closing = Curves.easeIn.transform(_exitSpan(t, 0, _bubbleOutMs));
    return opening * (1 - closing);
  }

  /// 0..1 through the tap hop, null when OJO is not hopping.
  double? hop(Duration t) {
    if (!hops || t < tappedAt! || t >= tappedAt! + hopLength) return null;
    return (t - tappedAt!).inMicroseconds / hopLength.inMicroseconds;
  }

  /// Reduce motion: the whole peek fades in and out instead of sliding.
  double fade(Duration t) =>
      _span(t, _start, _fadeMs) * (1 - _exitSpan(t, 0, _fadeMs));

  /// True while nothing changes, so the screen need not be redrawn for the clock.
  bool isSteady(Duration t) => t >= start + enterEnd && t < exitStart;
}
