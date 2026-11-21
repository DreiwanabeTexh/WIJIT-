// DEV-ONLY probe for spec 004. Not shipped (lives outside lib/).
// Run: flutter run -d <device-id> -t tool/context_gate_probe.dart
// Prints a snapshot every 3 s to the console as `PROBE ...`, 40 times (2 minutes), so you can
// switch apps / toggle Do Not Disturb while it runs.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wijit/platform/method_channel_context_gate.dart';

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

  @override
  void initState() {
    super.initState();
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
