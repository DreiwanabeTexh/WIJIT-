// DEV-ONLY debug screen for spec 011. Not shipped (lives outside lib/).
// Run: flutter run -d <device-id> -t tool/background_debug.dart
// "Start + nudge in 20 s" starts background mode and asks the background Dart code to show one
// bubble 20 seconds later, so you can close the app and watch it still appear.
// The nudge argument exists only on the raw channel; the real app never sends it.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wijit/background/background_entrypoint.dart'; // ignore: unused_import
import 'package:wijit/overlay/overlay_entrypoint.dart'; // ignore: unused_import
import 'package:wijit/platform/method_channel_context_gate.dart';

const _channel = MethodChannel(MethodChannelContextGate.channelName);

void main() => runApp(const _Debug());

class _Debug extends StatefulWidget {
  const _Debug();

  @override
  State<_Debug> createState() => _DebugState();
}

class _DebugState extends State<_Debug> {
  final _log = <String>[];

  void _add(String line) {
    debugPrint(line);
    setState(() => _log.insert(0, line));
  }

  Future<void> _call(String method, [Object? args]) async {
    try {
      final r = await _channel.invokeMethod<Object?>(method, args);
      _add('$method -> ${r ?? "ok"}');
    } on PlatformException catch (e) {
      _add('$method failed: ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('OJO background debug')),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            FilledButton(
              onPressed: () => _call('startBackground', {'demoNudgeInSeconds': 20}),
              child: const Text('Start + nudge in 20 s'),
            ),
            FilledButton(
              onPressed: () => _call('startBackground'),
              child: const Text('Start (no nudge)'),
            ),
            OutlinedButton(
              onPressed: () => _call('stopBackground'),
              child: const Text('Stop'),
            ),
            OutlinedButton(
              onPressed: () => _call('isBackgroundRunning'),
              child: const Text('Is it running?'),
            ),
            const SizedBox(height: 12),
            for (final l in _log) Text(l, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
