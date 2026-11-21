// DEV-ONLY debug screen for spec 005. Not shipped (lives outside lib/).
// Run: flutter run -d <device-id> -t tool/overlay_debug.dart
// Buttons show OJO over whatever app you switch to next. Events print as `OVERLAY_EVENT ...`.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// ignore: unused_import
import 'package:wijit/overlay/overlay_entrypoint.dart'; // keeps overlayMain in the build
import 'package:wijit/platform/method_channel_context_gate.dart';
import 'package:wijit/platform/overlay_request.dart';

void main() => runApp(const _Debug());

class _Debug extends StatefulWidget {
  const _Debug();

  @override
  State<_Debug> createState() => _DebugState();
}

class _DebugState extends State<_Debug> {
  final _gate = MethodChannelContextGate();
  final _log = <String>[];
  StreamSubscription<Object?>? _sub;
  var _n = 0;

  @override
  void initState() {
    super.initState();
    _sub = _gate.overlayEvents.listen((e) => _add('OVERLAY_EVENT ${e.name}'));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _add(String line) {
    debugPrint(line);
    if (mounted) setState(() => _log.insert(0, line));
  }

  Future<void> _show(OverlayCorner corner) async {
    try {
      await _gate.showOverlay(OverlayRequest(
        pose: 'peek',
        text: 'Had some water lately? (${++_n})',
        actionLabel: 'In a bit',
        corner: corner,
      ));
      _add('OVERLAY_SHOW ok ${corner.name}');
    } on PlatformException catch (e) {
      _add('OVERLAY_SHOW refused ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('OJO overlay debug')),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            FilledButton(
              onPressed: () => _show(OverlayCorner.bottomLeft),
              child: const Text('Show OJO bottom-left'),
            ),
            FilledButton(
              onPressed: () => _show(OverlayCorner.bottomRight),
              child: const Text('Show OJO bottom-right'),
            ),
            OutlinedButton(
              onPressed: () async {
                await _gate.hideOverlay();
                _add('OVERLAY_HIDE requested');
              },
              child: const Text('Hide'),
            ),
            const SizedBox(height: 12),
            for (final l in _log) Text(l, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
