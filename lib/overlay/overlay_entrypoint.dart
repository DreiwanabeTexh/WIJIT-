// Entrypoint run by the SECOND FlutterEngine inside the overlay window
// (ADR-0001, spec 005). `lib/main.dart` imports this library so the entrypoint
// survives release tree-shaking.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../ui/theme/wj_theme.dart';
import 'ojo_frames.dart';
import 'overlay_choreography.dart';

/// Private channel between the overlay engine and native; it only exists in the
/// overlay engine. Methods: `getRequest` (native replies with the request map)
/// and `action` (Dart tells native the button was tapped).
const _overlayChannel = MethodChannel('com.wijit/overlay');

@pragma('vm:entry-point')
Future<void> overlayMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The native retract timer starts about now; count the animation from here.
  final sinceStart = Stopwatch()..start();
  final request =
      await _overlayChannel.invokeMapMethod<String, Object?>('getRequest') ??
      const <String, Object?>{};
  final retractSeconds = request['retractSeconds'];
  runApp(
    OverlayApp(
      text: request['text'] as String? ?? '',
      actionLabel: request['actionLabel'] as String? ?? 'OK',
      alignment: request['corner'] == 'bottomRight'
          ? Alignment.bottomRight
          : Alignment.bottomLeft,
      pose: request['pose'] as String? ?? 'idle',
      // Native keeps the window 10 s today and does not pass this; the key is
      // read in case it ever does (always clamped to 8-12 s).
      retract: retractSeconds is int
          ? Duration(seconds: retractSeconds)
          : OverlayChoreography.defaultRetract,
      headStart: sinceStart.elapsed,
      onAction: () => _overlayChannel.invokeMethod<void>('action'),
    ),
  );
}

/// Transparent app that hosts the bubble inside the overlay window
/// (340 x 132 dp, never focusable; see OverlayController.kt).
///
/// OJO's peek is timed by [OverlayChoreography]: he walks (or rises) in, waves,
/// breathes and blinks, hops when the action is tapped, and leaves a moment
/// before native removes the window at the [retract] deadline.
class OverlayApp extends StatelessWidget {
  const OverlayApp({
    super.key,
    required this.text,
    required this.actionLabel,
    required this.alignment,
    required this.onAction,
    this.pose = 'idle',
    this.retract = OverlayChoreography.defaultRetract,
    this.headStart = Duration.zero,
    this.frameSeed,
  });

  final String text;
  final String actionLabel;
  final Alignment alignment;

  /// Which OJO to show beside the bubble (see `ojoFrameAt` for his frames).
  final String pose;

  /// When native removes the window (8-12 s after it was shown).
  final Duration retract;

  /// Time already spent before the first frame, so the exit lines up with the
  /// native timer.
  final Duration headStart;

  /// Fixes the blink timing (tests); null picks a random one.
  final int? frameSeed;

  /// Called once, when the action was tapped and OJO is on his way out.
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      color: Colors.transparent,
      theme: buildWjTheme(WjColors.light),
      home: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: alignment,
          child: _OverlayStage(
            text: text,
            actionLabel: actionLabel,
            fromRight: alignment == Alignment.bottomRight,
            pose: pose,
            retract: retract,
            headStart: headStart,
            frameSeed: frameSeed,
            onAction: onAction,
          ),
        ),
      ),
    );
  }
}

/// Runs the clock of one peek and draws OJO and the bubble from it.
class _OverlayStage extends StatefulWidget {
  const _OverlayStage({
    required this.text,
    required this.actionLabel,
    required this.fromRight,
    required this.pose,
    required this.retract,
    required this.headStart,
    required this.frameSeed,
    required this.onAction,
  });

  final String text, actionLabel, pose;
  final bool fromRight;
  final Duration retract, headStart;
  final int? frameSeed;
  final VoidCallback onAction;

  @override
  State<_OverlayStage> createState() => _OverlayStageState();
}

class _OverlayStageState extends State<_OverlayStage>
    with SingleTickerProviderStateMixin {
  static const _ojo = 80.0;

  /// How far a riser ducks: just behind the bubble's edge. A walker goes down to
  /// the floor instead, whose depth follows the bubble's height ([_floorDy]).
  static const _duckDy = 40.0;

  /// OJO's feet in his picture (the pack's frames sit on a baseline at 478/512).
  static const _feetY = _ojo * 478 / 512;

  /// How far outside his spot he walks in from and out to.
  static const _walkDx = 50.0;

  late final Ticker _ticker;
  final _clock = ValueNotifier<Duration>(Duration.zero);
  late final int _seed = widget.frameSeed ?? math.Random().nextInt(1 << 20);
  final _bubbleKey = GlobalKey();
  late final Widget _bubble = PlaceholderBubble(
    key: _bubbleKey,
    text: widget.text,
    actionLabel: widget.actionLabel,
    onAction: _onTap,
  );

  Duration? _tappedAt;
  bool _reduce = false, _started = false, _actionSent = false;

  OverlayChoreography get _plan => OverlayChoreography(
    pose: widget.pose,
    retract: widget.retract,
    tappedAt: _tappedAt,
  );

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_started) return;
    _started = true;
    if (_reduce) return; // still key frame, bubble shown, native removes it
    _precache();
    _clock.value = widget.headStart;
    _ticker.start();
  }

  /// Decode every picture the peek will use now, so no swap waits for one.
  void _precache() {
    final width = (_ojo * MediaQuery.devicePixelRatioOf(context)).round();
    final plan = OverlayChoreography(pose: widget.pose);
    final frames = {
      ...ojoFramesOf(widget.pose),
      'happy',
      if (plan.walksIn) ...['walk_1', 'walk_2', 'idle2', 'wave_1', 'wave_2'],
    };
    for (final f in frames) {
      if (!_plainName.hasMatch(f)) continue;
      precacheImage(
        ResizeImage.resizeIfNeeded(width, null, AssetImage(assetForFrame(f))),
        context,
        onError: (_, _) {},
      );
    }
  }

  void _onTick(Duration elapsed) {
    final t = widget.headStart + elapsed;
    _clock.value = t;
    final plan = _plan;
    final at = plan.actionAt;
    if (at != null && t >= at) _sendAction();
    if (t >= plan.exitEnd) {
      _ticker.stop(); // everything is gone; nothing to draw
    }
  }

  void _sendAction() {
    if (_actionSent) return;
    _actionSent = true;
    widget.onAction();
  }

  void _onTap() {
    if (_actionSent || _tappedAt != null) return;
    if (_reduce) {
      _sendAction();
      return;
    }
    final at = _clock.value;
    // Too late for a hop: the timeout exit is already under way.
    if (!OverlayChoreography(
      pose: widget.pose,
      retract: widget.retract,
      tappedAt: at,
    ).hops) {
      return _sendAction();
    }
    setState(() => _tappedAt = at);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  /// `wj-bounce`-like hop: squash, jump, land. Returns dy (px), scale x, y.
  static (double, double, double) _hop(double t) {
    double lerp(double a, double b, double f) => a + (b - a) * f;
    if (t < .25) {
      final f = t / .25;
      return (0, lerp(1, 1.08, f), lerp(1, .9, f));
    }
    if (t < .6) {
      final f = (t - .25) / .35;
      return (lerp(0, -14, f), lerp(1.08, .96, f), lerp(.9, 1.06, f));
    }
    final f = (t - .6) / .4;
    return (
      lerp(-14, 0, Curves.easeIn.transform(f)),
      lerp(.96, 1, f),
      lerp(1.06, 1, f),
    );
  }

  /// How far down OJO's spot is from the floor: his feet land just under the
  /// bubble's bottom edge (the bubble's top sits 46 dp below his top).
  double get _floorDy {
    // The bubble's size from the last layout (Element.size cannot be read
    // while building).
    final box = _bubbleKey.currentContext?.findRenderObject();
    final bubbleHeight = box is RenderBox && box.hasSize ? box.size.height : 48;
    return _PeekOverBubble._behindTop + bubbleHeight + 2 - _feetY;
  }

  @override
  Widget build(BuildContext context) {
    final front = widget.pose == 'peek';
    if (_reduce) {
      return _PeekOverBubble(
        fromRight: widget.fromRight,
        front: front,
        ojo: _OjoAvatar(frame: widget.pose, size: _ojo),
        bubble: _bubble,
      );
    }
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) {
        final t = _clock.value;
        final plan = _plan;
        return _PeekOverBubble(
          fromRight: widget.fromRight,
          front: front,
          ojo: _animatedOjo(plan, t),
          bubble: _animatedBubble(plan, t),
        );
      },
    );
  }

  Widget _animatedBubble(OverlayChoreography plan, Duration t) {
    final opacity = plan.bubbleOpacity(t);
    return IgnorePointer(
      ignoring: opacity < .6, // a closed or closing bubble cannot be tapped
      child: Opacity(
        key: const ValueKey('overlay-bubble'),
        opacity: opacity,
        child: Transform.scale(
          scale: plan.bubbleScale(t),
          alignment: widget.fromRight
              ? Alignment.bottomRight
              : Alignment.bottomLeft,
          child: _bubble,
        ),
      ),
    );
  }

  Widget _animatedOjo(OverlayChoreography plan, Duration t) {
    final side = widget.fromRight ? 1.0 : -1.0;
    final frame = plan.frameAt(t, seed: _seed);
    final walking = frame.startsWith('walk_');

    // Up over the bubble's edge, or ducked behind it (springs in, eases out).
    final exiting = t >= plan.exitStart;
    final rise = (exiting ? Curves.easeIn : WjCurves.springy).transform(
      plan.riseProgress(t),
    );
    var dy = (1 - rise) * (plan.walksIn ? _floorDy : _duckDy);
    // Walking in from the edge and back out to it, with a little step bounce.
    var dx = 0.0;
    if (plan.walksIn) {
      dx =
          side * (1 - Curves.easeOut.transform(plan.walkProgress(t))) * _walkDx;
      dx += side * Curves.easeIn.transform(plan.walkOutProgress(t)) * _walkDx;
      if (walking) dy -= 2.5 * math.sin(t.inMilliseconds / 140 * math.pi).abs();
    }
    final hop = plan.hopProgress(t);
    final (hopDy, sx, sy) = hop == null ? (0.0, 1.0, 1.0) : _hop(hop);

    return Opacity(
      key: const ValueKey('overlay-ojo-fade'),
      opacity: plan.ojoOpacity(t),
      child: Transform.translate(
        offset: Offset(dx, dy + hopDy),
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(sx, sy, 1),
          child: Transform.flip(
            key: const ValueKey('overlay-ojo-flip'),
            // The walk frames face left: mirror them for the left corner.
            flipX: walking && !widget.fromRight,
            child: _OjoAvatar(frame: frame, size: _ojo),
          ),
        ),
      ),
    );
  }
}

/// A frame name is a plain lowercase word (safe to build an asset path from).
final _plainName = RegExp(r'^[a-z][a-z0-9_]*$');

/// OJO stands behind the bubble at its screen-edge end, so only his head and
/// shoulders show over its top. The `peek` pose is just his head and paws, so it
/// goes in front instead, paws resting on the bubble.
class _PeekOverBubble extends StatelessWidget {
  const _PeekOverBubble({
    required this.fromRight,
    required this.front,
    required this.ojo,
    required this.bubble,
  });
  final bool fromRight, front;
  final Widget ojo, bubble;

  static const _size = 80.0;

  /// How far the bubble's top sits below OJO's top.
  static const _behindTop = 46.0, _frontTop = 62.0;

  @override
  Widget build(BuildContext context) {
    final avatar = Positioned(
      top: 0,
      left: fromRight ? null : 10,
      right: fromRight ? 10 : null,
      width: _size,
      height: _size,
      child: ojo,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (!front) avatar,
        Padding(
          padding: EdgeInsets.only(
            top: front ? _frontTop : _behindTop,
            bottom: 6,
          ),
          child: bubble,
        ),
        if (front) avatar,
      ],
    );
  }
}

/// One of OJO's frames. A missing or oddly named one shows nothing instead of
/// crashing. Gapless, so a swap keeps the old picture until the new one is
/// decoded; decoded at its on-screen size to keep the second engine small.
class _OjoAvatar extends StatelessWidget {
  const _OjoAvatar({required this.frame, required this.size});

  final String frame;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (!_plainName.hasMatch(frame)) return const SizedBox.shrink();
    return Image.asset(
      assetForFrame(frame),
      key: const ValueKey('overlay-ojo'),
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) => const SizedBox.shrink(),
    );
  }
}

/// The overlay's speech bubble, styled to the Figma design: frosted lavender glass,
/// rounded 22, purple pill reply. Keep the graded hierarchy
/// `Container -> Row -> (Text, Button)` and the three inputs. (The in-app preview
/// twin with countdown and replies is `SpeechBubble` in `lib/ui/widgets/`.)
class PlaceholderBubble extends StatelessWidget {
  const PlaceholderBubble({
    super.key,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    const c = WjColors.light;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: Colors.white, // solid: OJO can stand behind it
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.lav.withValues(alpha: .7)),
        boxShadow: [
          BoxShadow(
            color: WjColors.purple.withValues(alpha: .28),
            blurRadius: 18,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: WjText.label.copyWith(
                fontSize: 14.5,
                height: 1.2,
                color: c.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              backgroundColor: WjColors.purple,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              textStyle: WjText.label.copyWith(fontSize: 14),
            ),
            child: Text(actionLabel, maxLines: 1),
          ),
        ],
      ),
    );
  }
}
