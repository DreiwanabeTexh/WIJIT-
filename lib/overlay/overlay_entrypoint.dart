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
import '../ui/widgets/spot_composition.dart';
import '../ui/widgets/walk_by_composition.dart';
import 'peek_timeline.dart';
import 'sneak_timeline.dart';
import 'stage_geometry.dart';
import 'walk_by_timeline.dart';

/// Private channel between the overlay engine and native; it only exists in the
/// overlay engine. Methods: `getRequest` (native replies with the request map),
/// `action` (Dart tells native the button was tapped) and `moveTo` (spec 015:
/// Dart asks native to move the window to another spot).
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
      onMove: (spot) => _overlayChannel.invokeMethod<void>('moveTo', spot),
    ),
  );
}

/// Transparent app that hosts one peek inside the overlay window (never
/// focusable; see OverlayController.kt). Native sizes and places the window
/// for the request's [stage] (spec 015, see [StageGeometry]):
///
/// * [OjoStage.corner] (and old requests without a stage): the same
///   [PeekComposition] as the Settings preview, flush to the bottom corner.
///   OJO peeks in, the bubble pops in above him, and on a tap or at the
///   timeout the bubble shrinks and he slides back out. [PeekTimeline] holds
///   the timing; the exit ends just before native removes the window at
///   [retract].
/// * [OjoStage.edge], [OjoStage.top], [OjoStage.bottom]: the same peek from
///   another spot ([SpotComposition]).
/// * [OjoStage.walk], [OjoStage.run], [OjoStage.trip]: a walk-by across the
///   bottom strip ([WalkByComposition], [WalkByTimeline]); its window takes
///   no taps, so the bubble has no button and the action is never reported.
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
    this.stage = OjoStage.corner,
    this.onMove,
  });

  /// Builds the app from the request map native hands over (`getRequest`).
  factory OverlayApp.fromRequest(
    Map<String, Object?> request, {
    required Duration headStart,
    required VoidCallback onAction,
    ValueChanged<Map<String, String>>? onMove,
  }) {
    final retractSeconds = request['retractSeconds'];
    final stage = request['stage'];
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
      stage: OjoStage.fromName(stage is String ? stage : null),
      onMove: onMove,
    );
  }

  final String text;
  final String actionLabel;

  /// The user's corner: the side OJO peeks from (bottomLeft or bottomRight).
  final Alignment alignment;

  /// An [EmoteBurst] name OJO pops out once he is in; null or unknown, none.
  final String? emote;

  /// A two-beat chat: the first tap swaps the bubble to [reveal] (button
  /// [revealLabel], default 'Haha'; OJO pops [revealEmote]) instead of closing
  /// it. The second tap closes as usual. Null: one beat. A walk-by shows the
  /// punchline by itself halfway through his line.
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

  /// Where and how OJO shows up (spec 015).
  final OjoStage stage;

  /// Asks native to move the window (`moveTo` with `stage` and `corner`):
  /// the sneaky peek hops between spots.
  final ValueChanged<Map<String, String>>? onMove;

  bool get _left => alignment != Alignment.bottomRight;

  @override
  Widget build(BuildContext context) {
    final pose = OjoPose.fromAssetPose(this.pose);
    final prop = PuppetProp.values.asNameMap()[this.prop];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      color: Colors.transparent,
      theme: buildWjTheme(WjColors.light),
      home: Material(
        type: MaterialType.transparency,
        child: stage.walkBy
            ? _WalkByStage(
                stage: stage,
                left: _left,
                text: text,
                pose: pose,
                prop: prop,
                retract: retract,
                headStart: headStart,
                emote: emote,
                reveal: reveal,
                revealEmote: revealEmote,
              )
            : _OverlayStage(
                stage: stage,
                text: text,
                actionLabel: actionLabel,
                left: _left,
                pose: pose,
                prop: prop,
                retract: retract,
                headStart: headStart,
                onAction: onAction,
                onMove: onMove,
                emote: emote,
                reveal: reveal,
                revealLabel: revealLabel,
                revealEmote: revealEmote,
              ),
      ),
    );
  }
}

/// Runs the clock of one peek (corner or another spot, or the sneaky peek's
/// hide-and-seek and then its corner peek) and draws the composition from it.
class _OverlayStage extends StatefulWidget {
  const _OverlayStage({
    required this.stage,
    required this.text,
    required this.actionLabel,
    required this.left,
    required this.pose,
    this.prop,
    required this.retract,
    required this.headStart,
    required this.onAction,
    this.onMove,
    this.emote,
    this.reveal,
    this.revealLabel,
    this.revealEmote,
  });

  final OjoStage stage;
  final String? emote, reveal, revealLabel, revealEmote;
  final String text, actionLabel;
  final bool left;
  final OjoPose pose;
  final PuppetProp? prop;
  final Duration retract, headStart;
  final VoidCallback onAction;
  final ValueChanged<Map<String, String>>? onMove;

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
  static const _emoteDelay = Duration(milliseconds: 750);
  bool _reduce = false, _started = false, _actionSent = false;

  /// The sneaky peek's hide-and-seek (a tap cuts it short), and the spot its
  /// window was last moved to.
  SneakTimeline _sneak = const SneakTimeline();
  SneakSpot? _movedTo;

  /// After the hide-and-seek he comes in with a cheeky face for this long.
  static const _cheeky = Duration(milliseconds: 1600);

  /// A sneaky peek plays hide-and-seek first (not with reduce motion).
  bool get _sneaking => widget.stage == OjoStage.sneak && !_reduce;

  /// When the peek itself starts (after the hide-and-seek).
  Duration get _peekStart => _sneaking ? _sneak.peekStart : Duration.zero;

  PeekTimeline get _plan => PeekTimeline(
    retract: widget.retract,
    tappedAt: _tappedAt,
    start: _peekStart,
  );

  /// Hanging from the top he sways and popping up he squashes, on the clock.
  bool get _alwaysMoving =>
      widget.stage == OjoStage.top || widget.stage == OjoStage.bottom;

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
    final start = revealed ?? _peekStart + _emoteDelay;
    if (t < start) return null;
    final p = (t - start).inMicroseconds / EmoteBurst.length.inMicroseconds;
    return p < 1 ? (name, p) : null;
  }

  void _onTick(Duration elapsed) {
    final t = _now = widget.headStart + elapsed;
    if (_sneaking) _moveFor(t);
    final plan = _plan;
    final at = plan.actionAt;
    if (at != null && t >= at) _sendAction();
    // While everything holds still the clock need not redraw anything.
    final emoting = _emoteAt(t) != null || _emoteAt(_clock.value) != null;
    final moving = _alwaysMoving && !_reduce;
    if (moving ||
        emoting ||
        !(plan.isSteady(t) && plan.isSteady(_clock.value))) {
      _clock.value = t;
    }
    if (t >= plan.exitEnd) _ticker.stop(); // everything is gone
  }

  /// Asks native to move the window when the sneaky OJO changes spot: the
  /// opposite bottom corner, the edge on the user's side, then the user's
  /// corner (native only moves the window).
  void _moveFor(Duration t) {
    final spot = _sneak.spotAt(t);
    if (spot == _movedTo) return;
    _movedTo = spot;
    final mine = widget.left ? 'bottomLeft' : 'bottomRight';
    final other = widget.left ? 'bottomRight' : 'bottomLeft';
    widget.onMove?.call({
      'stage': spot == SneakSpot.edge ? 'edge' : 'corner',
      'corner': spot == SneakSpot.opposite ? other : mine,
    });
  }

  /// A tap during the hide-and-seek: the peek starts now.
  void _onHideTap() {
    if (!_sneaking || _sneak.spotAt(_now) == SneakSpot.peek) return;
    setState(() => _sneak = _sneak.peekAt(_now));
    _moveFor(_now);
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

  Alignment get _alignment {
    final left = widget.left;
    return switch (widget.stage) {
      OjoStage.edge => left ? Alignment.centerLeft : Alignment.centerRight,
      OjoStage.top => left ? Alignment.topLeft : Alignment.topRight,
      OjoStage.bottom => Alignment.bottomCenter,
      _ => left ? Alignment.bottomLeft : Alignment.bottomRight,
    };
  }

  /// The sneaky OJO hiding and seeking at [t] in [spot]: only his ears and
  /// eyes at the opposite corner, only his eyes round the edge, no bubble. A
  /// tap anywhere on him jumps to the peek.
  Widget _hiding(SneakSpot spot, Duration t) {
    final left = widget.left;
    final rise = _sneak.riseAt(t);
    final opposite = spot == SneakSpot.opposite;
    return Align(
      alignment: opposite
          ? (left ? Alignment.bottomRight : Alignment.bottomLeft)
          : (left ? Alignment.centerLeft : Alignment.centerRight),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onHideTap,
        child: opposite
            ? PeekComposition(
                pose: OjoPose.curious,
                prop: widget.prop,
                left: !left,
                text: widget.text,
                actionLabel: widget.actionLabel,
                ojoIn: .74 * rise,
                bubbleIn: 0,
              )
            : SpotComposition(
                spot: OjoStage.edge,
                pose: OjoPose.curious,
                prop: widget.prop,
                left: left,
                text: widget.text,
                actionLabel: widget.actionLabel,
                ojoIn: .78 * rise,
                bubbleIn: 0,
                time: t,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Duration>(
      valueListenable: _clock,
      builder: (context, t, _) {
        if (_sneaking) {
          final spot = _sneak.spotAt(t);
          if (spot != SneakSpot.peek) return _hiding(spot, t);
        }
        return Align(alignment: _alignment, child: _peek(t));
      },
    );
  }

  Widget _peek(Duration t) {
    final plan = _plan;
    final revealed = _revealedAt != null;
    final emote = _emoteAt(t);
    // A tap (or the punchline) makes him happy, and the sneaky OJO
    // comes in from his hide-and-seek with a cheeky grin.
    final cheeky = _sneaking && t < _peekStart + _cheeky;
    final pose = _tappedAt == null && !revealed && !cheeky
        ? widget.pose
        : OjoPose.wave;
    final text = revealed ? widget.reveal! : widget.text;
    final label = revealed
        ? (widget.revealLabel ?? 'Haha')
        : widget.actionLabel;
    final ojoIn = _reduce ? 1.0 : plan.ojoIn(t);
    final bubbleIn = _reduce ? 1.0 : plan.bubbleIn(t);
    final hop = _reduce ? null : plan.hop(t);
    final Widget peek = switch (widget.stage) {
      OjoStage.edge || OjoStage.top || OjoStage.bottom => SpotComposition(
        spot: widget.stage,
        pose: pose,
        prop: widget.prop,
        left: widget.left,
        text: text,
        actionLabel: label,
        emote: emote?.$1,
        emoteT: emote?.$2,
        onAction: _onTap,
        ojoIn: ojoIn,
        bubbleIn: bubbleIn,
        hop: hop,
        // Reduce motion: he hangs still.
        time: _reduce ? Duration.zero : t,
      ),
      _ => PeekComposition(
        pose: pose,
        prop: widget.prop,
        left: widget.left,
        text: text,
        actionLabel: label,
        emote: emote?.$1,
        emoteT: emote?.$2,
        onAction: _onTap,
        ojoIn: ojoIn,
        bubbleIn: bubbleIn,
        hop: hop,
      ),
    };
    if (!_reduce) return peek;
    // Reduce motion: nothing slides or hops, the peek just fades.
    return Opacity(
      key: const ValueKey('overlay-fade'),
      opacity: plan.fade(t),
      child: peek,
    );
  }
}

/// Runs the clock of one walk-by and draws it across the bottom strip.
class _WalkByStage extends StatefulWidget {
  const _WalkByStage({
    required this.stage,
    required this.left,
    required this.text,
    required this.pose,
    this.prop,
    required this.retract,
    required this.headStart,
    this.emote,
    this.reveal,
    this.revealEmote,
  });

  final OjoStage stage;
  final bool left;
  final String text;
  final OjoPose pose;
  final PuppetProp? prop;
  final Duration retract, headStart;
  final String? emote, reveal, revealEmote;

  @override
  State<_WalkByStage> createState() => _WalkByStageState();
}

class _WalkByStageState extends State<_WalkByStage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  late final _clock = ValueNotifier<Duration>(widget.headStart);
  bool _reduce = false, _started = false;

  WalkByTimeline get _plan => WalkByTimeline(
    stage: widget.stage,
    left: widget.left,
    retract: widget.retract,
    reduce: _reduce,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_started) return;
    _started = true;
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final t = _clock.value = widget.headStart + elapsed;
    if (_plan.isOver(t)) _ticker.stop(); // he is gone
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  /// The running emote at [t]: his line's, or the punchline's once it shows.
  (String, double)? _emoteAt(WalkByTimeline plan, Duration t) {
    final revealed = widget.reveal != null && t >= plan.revealAt;
    final name = revealed ? widget.revealEmote : widget.emote;
    final start = revealed ? plan.revealAt : plan.emoteStart;
    if (name == null || t < start) return null;
    final p = (t - start).inMicroseconds / EmoteBurst.length.inMicroseconds;
    return p < 1 ? (name, p) : null;
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(
        builder: (context, box) => ValueListenableBuilder<Duration>(
          valueListenable: _clock,
          builder: (context, t, _) {
            final plan = _plan;
            final width = box.maxWidth;
            final feetX = plan.feetX(t, width);
            final line = plan.lineAt(t);
            final emote = _emoteAt(plan, t);
            final walkBy = WalkByComposition(
              width: width,
              feetX: feetX,
              pose: plan.poseAt(t, widget.pose),
              adjust: (f) => plan.gait(f, t),
              prop: widget.prop,
              text: switch (line) {
                WalkByLine.oops => WalkByTimeline.oops,
                WalkByLine.reveal => widget.reveal ?? widget.text,
                WalkByLine.line => widget.text,
              },
              bubbleOpen: plan.bubbleOpen(t),
              // Running, he leans into the way: point at his head.
              bubbleX: widget.stage == OjoStage.run && !_reduce
                  ? feetX + plan.dir * 12
                  : feetX,
              dizzy: plan.dizzy(t) ? t.inMicroseconds / 1e6 : null,
              dust: plan.dust(t, width),
              dir: plan.dir,
              emote: emote?.$1,
              emoteT: emote?.$2,
            );
            if (!_reduce) return walkBy;
            return Opacity(
              key: const ValueKey('overlay-fade'),
              opacity: plan.fade(t),
              child: walkBy,
            );
          },
        ),
      ),
    );
  }
}
