// Entrypoint run by the SECOND FlutterEngine inside the overlay window
// (ADR-0001, spec 005). `lib/main.dart` imports this library so the entrypoint
// survives release tree-shaking.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../ui/theme/wj_theme.dart';
import '../ui/widgets/emote_burst.dart';
import '../ui/widgets/ojo.dart';
import '../ui/widgets/ojo_puppet_parts.dart';
import '../ui/widgets/peek_composition.dart';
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
  runApp(
    OverlayApp.fromRequest(
      request,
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
    this.prop,
    this.retract = PeekTimeline.defaultRetract,
    this.headStart = Duration.zero,
    this.emote,
    this.reveal,
    this.revealLabel,
    this.revealEmote,
  });

  /// Builds the app from the request map native hands over (`getRequest`).
  factory OverlayApp.fromRequest(
    Map<String, Object?> request, {
    required Duration headStart,
    required VoidCallback onAction,
  }) {
    final retractSeconds = request['retractSeconds'];
    return OverlayApp(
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
      headStart: headStart,
      onAction: onAction,
      prop: request['prop'] as String?,
      emote: request['emote'] as String?,
      reveal: request['reveal'] as String?,
      revealLabel: request['revealLabel'] as String?,
      revealEmote: request['revealEmote'] as String?,
    );
  }

  final String text;
  final String actionLabel;
  final Alignment alignment;

  /// An [EmoteBurst] name OJO pops out once he is in; null or unknown, none.
  final String? emote;

  /// A two-beat chat: the first tap swaps the bubble to [reveal] (button
  /// [revealLabel], default 'Haha'; OJO pops [revealEmote]) instead of closing
  /// it. The second tap closes as usual. Null: one beat.
  final String? reveal, revealLabel, revealEmote;

  /// Which mood OJO peeks in with (an `ojoPoses` name, see [OjoPose]).
  final String pose;

  /// What OJO holds up ('cup', 'phone'); null or an unknown name, nothing.
  final String? prop;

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
            prop: PuppetProp.values.asNameMap()[prop],
            retract: retract,
            headStart: headStart,
            onAction: onAction,
            emote: emote,
            reveal: reveal,
            revealLabel: revealLabel,
            revealEmote: revealEmote,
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
    this.prop,
    required this.retract,
    required this.headStart,
    required this.onAction,
    this.emote,
    this.reveal,
    this.revealLabel,
    this.revealEmote,
  });

  final String? emote, reveal, revealLabel, revealEmote;
  final String text, actionLabel;
  final bool left;
  final OjoPose pose;
  final PuppetProp? prop;
  final Duration retract, headStart;
  final VoidCallback onAction;

  @override
  State<_OverlayStage> createState() => _OverlayStageState();
}

class _OverlayStageState extends State<_OverlayStage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final _clock = ValueNotifier<Duration>(widget.headStart);

  Duration? _tappedAt, _revealedAt;

  /// The time of the last frame (the clock below stops while nothing moves).
  late Duration _now = widget.headStart;

  /// OJO pops his emote this long after the peek starts (he is in by then),
  /// and it plays for [EmoteBurst.length].
  static const _emoteStart = Duration(milliseconds: 750);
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
    _ticker.start();
  }

  /// The running emote at [t]: its name and progress 0 to 1, or null.
  (String, double)? _emoteAt(Duration t) {
    final revealed = _revealedAt;
    final name = revealed == null ? widget.emote : widget.revealEmote;
    if (name == null) return null;
    final start = revealed ?? _emoteStart;
    if (t < start) return null;
    final p = (t - start).inMicroseconds / EmoteBurst.length.inMicroseconds;
    return p < 1 ? (name, p) : null;
  }

  void _onTick(Duration elapsed) {
    final t = _now = widget.headStart + elapsed;
    final plan = _plan;
    final at = plan.actionAt;
    if (at != null && t >= at) _sendAction();
    // While everything holds still the clock need not redraw anything.
    final emoting = _emoteAt(t) != null || _emoteAt(_clock.value) != null;
    if (emoting || !(plan.isSteady(t) && plan.isSteady(_clock.value))) {
      _clock.value = t;
    }
    if (t >= plan.exitEnd) _ticker.stop(); // everything is gone
  }

  void _sendAction() {
    if (_actionSent) return;
    _actionSent = true;
    widget.onAction();
  }

  void _onTap() {
    if (_actionSent || _tappedAt != null) return;
    // Beat one of a two-beat chat: show the punchline, stay.
    if (widget.reveal != null && _revealedAt == null) {
      return setState(() => _revealedAt = _now);
    }
    if (_reduce) return _sendAction();
    final at = _now;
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
        final revealed = _revealedAt != null;
        final emote = _emoteAt(t);
        final peek = PeekComposition(
          // A tap (or the punchline) makes him happy.
          pose: _tappedAt == null && !revealed ? widget.pose : OjoPose.wave,
          prop: widget.prop,
          left: widget.left,
          text: revealed ? widget.reveal! : widget.text,
          actionLabel: revealed
              ? (widget.revealLabel ?? 'Haha')
              : widget.actionLabel,
          emote: emote?.$1,
          emoteT: emote?.$2,
          onAction: _onTap,
          ojoIn: _reduce ? 1 : plan.ojoIn(t),
          bubbleIn: _reduce ? 1 : plan.bubbleIn(t),
          hop: _reduce ? null : plan.hop(t),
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
