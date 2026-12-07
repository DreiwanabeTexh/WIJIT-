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
/// (340 x 96 dp, never focusable; see OverlayController.kt).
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
          // OJO sits on the screen-edge side of the bubble and peeks in from there.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            textDirection: right ? TextDirection.rtl : TextDirection.ltr,
            children: [
              _PeekIn(
                fromRight: right,
                child: _OjoAvatar(pose: pose),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: _PeekIn(
                  fromRight: right,
                  delay: const Duration(milliseconds: 120),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: PlaceholderBubble(
                      text: text,
                      actionLabel: actionLabel,
                      onAction: onAction,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slides and fades in from the screen edge (the design's `wj-peek-in`).
class _PeekIn extends StatefulWidget {
  const _PeekIn({
    required this.child,
    required this.fromRight,
    this.delay = Duration.zero,
  });
  final Widget child;
  final bool fromRight;
  final Duration delay;

  @override
  State<_PeekIn> createState() => _PeekInState();
}

class _PeekInState extends State<_PeekIn> with SingleTickerProviderStateMixin {
  // The delay is part of the animation (an Interval), so no timer outlives the widget.
  late final _total = widget.delay + const Duration(milliseconds: 520);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();
  late final double _start =
      widget.delay.inMicroseconds / _total.inMicroseconds;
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
  const _OjoAvatar({required this.pose});

  final String pose;

  static final _plainName = RegExp(r'^[a-z][a-z0-9_]*$');

  @override
  Widget build(BuildContext context) {
    if (!_plainName.hasMatch(pose)) return const SizedBox.shrink();
    return Image.asset(
      'assets/ojo/ojo_$pose.png',
      width: 76,
      height: 76,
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
        color: Colors.white.withValues(alpha: .97),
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
