// Entrypoint run by the SECOND FlutterEngine inside the overlay window
// (ADR-0001, spec 005). `lib/main.dart` imports this library so the entrypoint
// survives release tree-shaking.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ui/theme/wj_theme.dart';

/// Private channel between the overlay engine and native; it only exists in the
/// overlay engine. Methods: `getRequest` (native replies with the request map)
/// and `action` (Dart tells native the button was tapped).
const _overlayChannel = MethodChannel('com.wijit/overlay');

@pragma('vm:entry-point')
Future<void> overlayMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  final request =
      await _overlayChannel.invokeMapMethod<String, Object?>('getRequest') ??
      const <String, Object?>{};
  runApp(
    OverlayApp(
      text: request['text'] as String? ?? '',
      actionLabel: request['actionLabel'] as String? ?? 'OK',
      alignment: request['corner'] == 'bottomRight'
          ? Alignment.bottomRight
          : Alignment.bottomLeft,
      pose: request['pose'] as String? ?? 'idle',
      onAction: () => _overlayChannel.invokeMethod<void>('action'),
    ),
  );
}

/// Transparent app that hosts the bubble inside the overlay window
/// (340 x 132 dp, never focusable; see OverlayController.kt).
class OverlayApp extends StatelessWidget {
  const OverlayApp({
    super.key,
    required this.text,
    required this.actionLabel,
    required this.alignment,
    required this.onAction,
    this.pose = 'idle',
  });

  final String text;
  final String actionLabel;
  final Alignment alignment;

  /// Which OJO picture to show beside the bubble (`assets/ojo/ojo_<pose>.png`).
  final String pose;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final right = alignment == Alignment.bottomRight;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      color: Colors.transparent,
      theme: buildWjTheme(WjColors.light),
      home: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: alignment,
          child: _PeekIn(
            fromRight: right,
            child: _PeekOverBubble(
              fromRight: right,
              pose: pose,
              bubble: PlaceholderBubble(
                text: text,
                actionLabel: actionLabel,
                onAction: onAction,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// OJO peeks over the top of the bubble, at its screen-edge end: he stands
/// behind it, so only his head and shoulders show. The `peek` pose is just his
/// head and paws, so it goes in front instead, paws resting on the bubble.
class _PeekOverBubble extends StatelessWidget {
  const _PeekOverBubble({
    required this.fromRight,
    required this.pose,
    required this.bubble,
  });
  final bool fromRight;
  final String pose;
  final Widget bubble;

  static const _ojo = 80.0;

  /// How far the bubble's top sits below OJO's top.
  static const _behindTop = 46.0, _frontTop = 62.0;

  @override
  Widget build(BuildContext context) {
    final front = pose == 'peek';
    final top = front ? _frontTop : _behindTop;
    final ojo = Positioned(
      top: 0,
      left: fromRight ? null : 10,
      right: fromRight ? 10 : null,
      width: _ojo,
      height: _ojo,
      child: _PeekUp(
        child: _OjoAvatar(pose: pose, size: _ojo),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (!front) ojo,
        Padding(
          padding: EdgeInsets.only(top: top, bottom: 6),
          child: bubble,
        ),
        if (front) ojo,
      ],
    );
  }
}

/// OJO rises from behind the bubble a moment after it lands.
class _PeekUp extends StatefulWidget {
  const _PeekUp({required this.child});
  final Widget child;

  @override
  State<_PeekUp> createState() => _PeekUpState();
}

class _PeekUpState extends State<_PeekUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 820),
  )..forward();
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: const Interval(.35, 1, curve: WjCurves.springy),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, (1 - _t.value) * 40),
      child: child,
    ),
    child: widget.child,
  );
}

/// Slides and fades in from the screen edge (the design's `wj-peek-in`).
class _PeekIn extends StatefulWidget {
  const _PeekIn({required this.child, required this.fromRight});
  final Widget child;
  final bool fromRight;

  @override
  State<_PeekIn> createState() => _PeekInState();
}

class _PeekInState extends State<_PeekIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  )..forward();
  static const double _start = 0;
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Interval(_start, 1),
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(_start, 1, curve: WjCurves.springy),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) => Opacity(
        opacity: _fade.value,
        child: Transform.translate(
          offset: Offset(
            (1 - _t.value) * (widget.fromRight ? 40 : -40),
            (1 - _t.value) * 24,
          ),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// OJO's picture. A missing or oddly named pose shows nothing instead of crashing.
class _OjoAvatar extends StatelessWidget {
  const _OjoAvatar({required this.pose, this.size = 76});

  final String pose;
  final double size;

  static final _plainName = RegExp(r'^[a-z][a-z0-9_]*$');

  @override
  Widget build(BuildContext context) {
    if (!_plainName.hasMatch(pose)) return const SizedBox.shrink();
    return Image.asset(
      'assets/ojo/ojo_$pose.png',
      width: size,
      height: size,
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
