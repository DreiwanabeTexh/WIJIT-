// Entrypoint run by the SECOND FlutterEngine inside the overlay window
// (ADR-0001, spec 005). `lib/main.dart` imports this library so the entrypoint
// survives release tree-shaking.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../ui/theme/wj_theme.dart';
import '../ui/widgets/ojo.dart';
import '../ui/widgets/peek_composition.dart';
import 'ojo_frames.dart';
import 'peek_timeline.dart';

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
      // The user's auto-retract time; native keeps the window for the same
      // (clamped, 8-12 s) time and the exit is timed to end just before it.
      retract: retractSeconds is num
          ? Duration(seconds: retractSeconds.round())
          : PeekTimeline.defaultRetract,
      headStart: sinceStart.elapsed,
      onAction: () => _overlayChannel.invokeMethod<void>('action'),
    ),
  );
}

/// Transparent app that hosts one peek inside the overlay window (272 x 204 dp,
/// flush to the screen corner, never focusable; see OverlayController.kt).
///
/// It draws the same [PeekComposition] as the Settings preview: OJO peeks in
/// from the corner, the bubble pops in above him, and on a tap or at the
/// timeout the bubble shrinks and he slides back out. [PeekTimeline] holds the
/// timing; the exit ends just before native removes the window at [retract].
class OverlayApp extends StatelessWidget {
  const OverlayApp({
    super.key,
    required this.text,
    required this.actionLabel,
    required this.alignment,
    required this.onAction,
    this.pose = 'idle',
    this.retract = PeekTimeline.defaultRetract,
    this.headStart = Duration.zero,
  });

  final String text;
  final String actionLabel;
  final Alignment alignment;

  /// Which OJO peeks in (an `ojoPoses` name; see `ojoFrameAt` for his frames).
  final String pose;

  /// When native removes the window (8-12 s after it was shown).
  final Duration retract;

  /// Time already spent before the first frame, so the exit lines up with the
  /// native timer.
  final Duration headStart;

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
            left: alignment != Alignment.bottomRight,
            pose: OjoPose.fromAssetPose(pose),
            retract: retract,
            headStart: headStart,
            onAction: onAction,
          ),
        ),
      ),
    );
  }
}

/// Runs the clock of one peek and draws the composition from it.
class _OverlayStage extends StatefulWidget {
  const _OverlayStage({
    required this.text,
    required this.actionLabel,
    required this.left,
    required this.pose,
    required this.retract,
    required this.headStart,
    required this.onAction,
  });

  final String text, actionLabel;
  final bool left;
  final OjoPose pose;
  final Duration retract, headStart;
  final VoidCallback onAction;

  @override
  State<_OverlayStage> createState() => _OverlayStageState();
}

class _OverlayStageState extends State<_OverlayStage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final _clock = ValueNotifier<Duration>(widget.headStart);

  Duration? _tappedAt;
  bool _reduce = false, _started = false, _actionSent = false;

  PeekTimeline get _plan =>
      PeekTimeline(retract: widget.retract, tappedAt: _tappedAt);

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
    if (!_reduce) _precacheReaction();
    _ticker.start();
  }

  /// Decode the happy reaction now, so the swap on a tap never waits for it
  /// (OJO's own pose frames are decoded by [Ojo]).
  void _precacheReaction() {
    for (final f in ojoFramesOf('happy')) {
      precacheImage(AssetImage(assetForFrame(f)), context, onError: (_, _) {});
    }
  }

  void _onTick(Duration elapsed) {
    final t = widget.headStart + elapsed;
    final plan = _plan;
    final at = plan.actionAt;
    if (at != null && t >= at) _sendAction();
    // While everything holds still the clock need not redraw anything.
    if (!(plan.isSteady(t) && plan.isSteady(_clock.value))) _clock.value = t;
    if (t >= plan.exitEnd) _ticker.stop(); // everything is gone
  }

  void _sendAction() {
    if (_actionSent) return;
    _actionSent = true;
    widget.onAction();
  }

  void _onTap() {
    if (_actionSent || _tappedAt != null) return;
    if (_reduce) return _sendAction();
    final at = _clock.value;
    // Too late for the hop: the timeout exit is already under way.
    if (!PeekTimeline(retract: widget.retract, tappedAt: at).hops) {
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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Duration>(
      valueListenable: _clock,
      builder: (context, t, _) {
        final plan = _plan;
        final peek = PeekComposition(
          // A tap makes him happy for the hop and the way out.
          pose: _tappedAt == null ? widget.pose : OjoPose.wave,
          left: widget.left,
          text: widget.text,
          actionLabel: widget.actionLabel,
          onAction: _onTap,
          ojoIn: _reduce ? 1 : plan.ojoIn(t),
          bubbleIn: _reduce ? 1 : plan.bubbleIn(t),
          hop: _reduce ? null : plan.hop(t),
          float: !_reduce,
        );
        if (!_reduce) return peek;
        // Reduce motion: nothing slides or hops, the peek just fades.
        return Opacity(
          key: const ValueKey('overlay-fade'),
          opacity: plan.fade(t),
          child: peek,
        );
      },
    );
  }
}
