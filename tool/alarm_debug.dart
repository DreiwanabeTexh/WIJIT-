// DEV-ONLY debug screen for spec 012. Not shipped (lives outside lib/).
// Run: flutter run -d <device-id> -t tool/alarm_debug.dart
// Schedules real alarms a few seconds ahead so you can close the app, lock the phone and
// watch/hear them ring. Events (rang / stopped / snoozed) print as `ALARM_EVENT ...`.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wijit/platform/alarm_request.dart';
import 'package:wijit/platform/alarm_scheduler.dart';
import 'package:wijit/platform/method_channel_alarm_scheduler.dart';

void main() => runApp(const _Debug());

class _Debug extends StatefulWidget {
  const _Debug();

  @override
  State<_Debug> createState() => _DebugState();
}

class _DebugState extends State<_Debug> {
  final _scheduler = MethodChannelAlarmScheduler();
  final _log = <String>[];
  StreamSubscription<Object?>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = _scheduler.events.listen((e) => _add('ALARM_EVENT ${e.id} ${e.type.name}'));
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

  Future<void> _schedule(int id, int seconds, AlarmKind kind, String title) async {
    try {
      await _scheduler.schedule(AlarmRequest(
        id: id,
        at: DateTime.now().add(Duration(seconds: seconds)),
        title: title,
        message: kind == AlarmKind.medication ? 'After breakfast' : 'Time to get up',
        kind: kind,
      ));
      _add('ALARM_SCHEDULED id=$id in ${seconds}s');
    } on AlarmRefused catch (e) {
      _add('ALARM_REFUSED id=$id ${e.reason}');
    }
  }

  Future<void> _list() async {
    final pending = await _scheduler.pending();
    _add('ALARM_PENDING ${pending.map((a) => "${a.id}@${a.at.toLocal().toIso8601String().substring(11, 19)}").join(", ")}');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('OJO alarm debug')),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            FilledButton(
              onPressed: () => _schedule(1, 60, AlarmKind.alarm, 'Wake up'),
              child: const Text('Alarm in 60 s'),
            ),
            FilledButton(
              onPressed: () => _schedule(2, 60, AlarmKind.medication, 'Vitamin C'),
              child: const Text('Medication in 60 s'),
            ),
            FilledButton(
              onPressed: () => _schedule(3, 20, AlarmKind.alarm, 'Quick test'),
              child: const Text('Alarm in 20 s'),
            ),
            OutlinedButton(onPressed: _list, child: const Text('List pending')),
            OutlinedButton(
              onPressed: () async {
                for (final a in await _scheduler.pending()) {
                  await _scheduler.cancel(a.id);
                }
                _add('ALARM_CANCELLED all');
              },
              child: const Text('Cancel all'),
            ),
            const SizedBox(height: 12),
            for (final l in _log) Text(l, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
