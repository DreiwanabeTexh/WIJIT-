// Entrypoint run by the SECOND FlutterEngine inside the overlay window
// (ADR-0001, spec 005). `lib/main.dart` imports this library so the entrypoint
// survives release tree-shaking.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

/// Transparent app that hosts the bubble inside the overlay window.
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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      color: Colors.transparent,
      home: Material(
        color: Colors.transparent,
        child: Align(
          alignment: alignment,
          // OJO sits on the screen-edge side of the bubble. The bubble widget itself
          // (graded hierarchy) is unchanged.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: alignment == Alignment.bottomRight
                ? TextDirection.rtl
                : TextDirection.ltr,
            children: [
              _OjoAvatar(pose: pose),
              const SizedBox(width: 8),
              Flexible(
                child: PlaceholderBubble(
                  text: text,
                  actionLabel: actionLabel,
                  onAction: onAction,
                ),
              ),
            ],
          ),
        ),
      ),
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
      width: 56,
      height: 56,
      errorBuilder: (context, error, stack) => const SizedBox.shrink(),
    );
  }
}

/// PLACEHOLDER speech bubble. Assets 2 replaces it with the final one; keep the
/// graded hierarchy `Container -> Row -> (Text, Button)` and the three inputs.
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xD9202020),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(text, style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
