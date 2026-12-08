/// The timeline of one overlay peek (pure maths, no widgets): when OJO walks in,
/// when the bubble opens, when he waves, hops on a tap, and when he leaves.
///
/// Everything is a function of the time since the overlay started, so it is
/// unit tested without a clock. The overlay window is removed by the native
/// side at the retract deadline (8-12 s, constitution V), so the exit starts
/// [exitLead] before it and is over [exitMargin] before it.
///
/// Two kinds of entrance (ms from the start):
/// - walkers (idle, happy, talk): walk in along the floor 0-700, the bubble
///   opens in front of him 700-1150, he rises behind it 800-1300 and waves
///   1000-1800 (idle and talk), then breathes and blinks.
/// - risers (peek, sleepy, shh): the bubble opens 0-450 and he rises over its
///   edge 350-850, then keeps to his own pose.
///
/// Exit (700 ms): he ducks behind the bubble (250 ms, 300 for risers); the
/// bubble shrinks and fades from 150 to 450 ms; walkers then walk out of the
/// window.
library;

import '../ui/theme/wj_theme.dart';
import 'ojo_frames.dart';

class OverlayChoreography {
  OverlayChoreography({
    required this.pose,
    Duration retract = defaultRetract,
    this.tappedAt,
  }) : retract = retract < minRetract
           ? minRetract
           : (retract > maxRetract ? maxRetract : retract);

  static const defaultRetract = Duration(seconds: 10);
  static const minRetract = Duration(seconds: 8);
  static const maxRetract = Duration(seconds: 12);

  /// The exit starts this long before the retract deadline...
  static const exitLead = Duration(milliseconds: 1150);

  /// ...takes this long...
  static const exitLength = Duration(milliseconds: 700);

  /// ...so OJO is gone this long before the window is removed.
  static const exitMargin = Duration(milliseconds: 450);

  /// A tap plays this happy hop before the exit.
  static const hopLength = Duration(milliseconds: 320);

  static const _walkers = {'idle', 'happy', 'talk'};
  static const _stepMs = 140; // one walk step
  static const _walkMs = 700, _bubbleMs = 450;
  static const _riseMs = 500, _waveFrom = 1000, _waveTo = 1800;
  static const _duckWalkerMs = 250, _duckRiserMs = 300;
  static const _bubbleOutFrom = 150, _bubbleOutMs = 300;

  final String pose;

  /// How long the native side keeps the window (clamped to 8-12 s).
  final Duration retract;

  /// When the user tapped the action, if they did.
  final Duration? tappedAt;

  bool get walksIn => _walkers.contains(pose);

  int get _bubbleFrom => walksIn ? _walkMs : 0;
  int get _riseFrom => walksIn ? 800 : 350;

  /// When OJO has settled in his spot (a tap waits for this).
  Duration get enterEnd => Duration(milliseconds: _riseFrom + _riseMs);

  /// Where the engaged frame schedule begins (after the welcome wave).
  int get _engageFrom {
    if (!walksIn) return _riseFrom + _riseMs;
    return pose == 'happy' ? _waveFrom : _waveTo;
  }

  int get _duckMs => walksIn ? _duckWalkerMs : _duckRiserMs;

  Duration get _timeoutExitStart => retract - exitLead;

  Duration get _hopStart =>
      tappedAt == null || tappedAt! < enterEnd ? enterEnd : tappedAt!;

  /// A tap that still has time to hop before the timeout exit takes over.
  bool get hops => tappedAt != null && _hopStart < _timeoutExitStart;

  Duration get exitStart {
    if (!hops) return _timeoutExitStart;
    final afterHop = _hopStart + hopLength;
    return afterHop < _timeoutExitStart ? afterHop : _timeoutExitStart;
  }

  Duration get exitEnd => exitStart + exitLength;

  /// When the app should tell native the action was tapped: once OJO has gone
  /// when he hopped, at once when the tap came too late for that. Null: no tap.
  Duration? get actionAt =>
      tappedAt == null ? null : (hops ? exitEnd : tappedAt);

  static double _clamp(num v) => v < 0 ? 0 : (v > 1 ? 1 : v.toDouble());
  static double _span(Duration t, int from, int length) =>
      _clamp((t.inMilliseconds - from) / length);

  /// 0..1 over the walk in (walkers); risers do not walk.
  double walkProgress(Duration t) => walksIn ? _span(t, 0, _walkMs) : 1;

  /// 0..1 over the walk out (walkers) during the exit.
  double walkOutProgress(Duration t) => walksIn
      ? _span(
          t,
          exitStart.inMilliseconds + _duckWalkerMs,
          exitLength.inMilliseconds - _duckWalkerMs,
        )
      : 0;

  /// 0..1 as the bubble opens (before the spring curve).
  double bubbleProgress(Duration t) => _span(t, _bubbleFrom, _bubbleMs);

  /// 0..1 over the exit.
  double exitProgress(Duration t) =>
      _span(t, exitStart.inMilliseconds, exitLength.inMilliseconds);

  /// 0 = ducked behind the bubble, 1 = up over its edge.
  double riseProgress(Duration t) {
    final up = _span(t, _riseFrom, _riseMs);
    final down = _span(t, exitStart.inMilliseconds, _duckMs);
    return up * (1 - down);
  }

  /// 0..1 through the tap hop, null when OJO is not hopping.
  double? hopProgress(Duration t) {
    if (!hops || t < _hopStart || t >= exitStart) return null;
    return (t - _hopStart).inMicroseconds /
        (exitStart - _hopStart).inMicroseconds;
  }

  double _bubbleOut(Duration t) =>
      _span(t, exitStart.inMilliseconds + _bubbleOutFrom, _bubbleOutMs);

  double bubbleOpacity(Duration t) {
    final opening = _clamp(bubbleProgress(t) * 3);
    final closing = 1 - _bubbleOut(t);
    return opening * closing;
  }

  /// The bubble's scale: springs from .86 to 1, shrinks a little on the way out.
  double bubbleScale(Duration t) {
    final opening = .86 + .14 * WjCurves.springy.transform(bubbleProgress(t));
    return opening - .08 * _bubbleOut(t);
  }

  double ojoOpacity(Duration t) {
    if (!walksIn) return _clamp(riseProgress(t) * 3);
    final entering = _clamp(t.inMilliseconds / 200);
    final leaving = 1 - _clamp((walkOutProgress(t) - .5) * 2);
    return entering * leaving;
  }

  /// The picture to show [t] after the overlay started.
  String frameAt(Duration t, {int seed = 0}) {
    final ms = t.inMilliseconds;
    final walkOutFrom = exitStart.inMilliseconds + _duckWalkerMs;
    if (walksIn && ms >= walkOutFrom) return _step(ms - walkOutFrom);
    if (hops && t >= _hopStart) return 'happy';
    if (walksIn) {
      if (ms < _walkMs) return _step(ms);
      if (ms < _waveFrom) return 'idle2';
      if (ms < _engageFrom) {
        return (ms - _waveFrom) ~/ 200 % 2 == 0 ? 'wave_1' : 'wave_2';
      }
    }
    return ojoFrameAt(
      pose,
      Duration(milliseconds: ms < _engageFrom ? 0 : ms - _engageFrom),
      seed: seed,
    );
  }

  static String _step(int ms) => ms ~/ _stepMs % 2 == 0 ? 'walk_1' : 'walk_2';
}
