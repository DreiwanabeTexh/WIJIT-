// DEV-ONLY probe for spec 004. Not shipped (lives outside lib/).
// Run: flutter run -d <device-id> -t tool/context_gate_probe.dart
// Prints a snapshot every 3 s to the console as `PROBE ...`, 40 times (2 minutes), so you can
// switch apps / toggle Do Not Disturb while it runs.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wijit/platform/method_channel_context_gate.dart';

/// Build with `--dart-define=PROBE_SCRIPT=true` to run the scripted detection harness (debug builds only).
const _script = bool.fromEnvironment('PROBE_SCRIPT');

const _gateChannel = MethodChannel(MethodChannelContextGate.channelName);

void main() => runApp(const _Probe());

class _Probe extends StatefulWidget {
  const _Probe();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  final _gate = MethodChannelContextGate();
  final _lines = <String>[];
  Timer? _timer;
  var _runs = 0;

  /// Scripted harness: in-call mode 5-14 s, silent media 23-35 s. Rotate the screen with
  /// `adb` in between (landscape 16-30 s) to check the fullscreen-video heuristic.
  void _startScript() {
    Future<void> at(int s, String m, [Map<String, Object?>? a]) =>
        Future<void>.delayed(Duration(seconds: s), () async {
          try {
            await _gateChannel.invokeMethod<void>(m, a);
            debugPrint('SCRIPT t+${s}s $m ${a ?? ""} ok');
          } catch (e) {
            debugPrint('SCRIPT t+${s}s $m failed: $e');
          }
        });
    at(5, 'debugSetAudioMode', {'mode': 3}); // MODE_IN_COMMUNICATION
    at(14, 'debugSetAudioMode', {'mode': 0}); // MODE_NORMAL
    at(23, 'debugPlaySilence', {'on': true});
    at(35, 'debugPlaySilence', {'on': false});
  }

  @override
  void initState() {
    super.initState();
    if (_script) _startScript();
    _timer = Timer.periodic(const Duration(seconds: 3), (t) async {
      if (++_runs > 40) {
        t.cancel();
        return;
      }
      final sw = Stopwatch()..start();
      final snap = await _gate.snapshot();
      final overlay = await _gate.hasOverlayPermission();
      final usage = await _gate.hasUsageAccess();
      final line = '$snap overlayPermission=$overlay usageAccess=$usage '
          '(${sw.elapsedMilliseconds} ms)';
      debugPrint('PROBE $line');
      if (mounted) setState(() => _lines.insert(0, line));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Context gate probe')),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [for (final l in _lines) Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l, style: const TextStyle(fontSize: 12)),
          )],
        ),
      ),
    );
  }
}
