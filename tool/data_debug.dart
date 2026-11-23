// Dev-only probe for Checkpoint 5 (never shipped — lives in `tool/`).
// Run on an emulator or phone to prove real WAL SQLite persistence survives a
// force-close / app restart:
//   flutter run -d <device-id> -t tool/data_debug.dart
import 'package:flutter/material.dart';
import 'package:wijit/data/data.dart';
import 'package:wijit/data/drift_data.dart';
import 'package:wijit/platform/overlay_request.dart';

void main() => runApp(const _DataDebugApp());

class _DataDebugApp extends StatelessWidget {
  const _DataDebugApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WIJIT Data Probe',
      home: const _DataDebugScreen(),
    );
  }
}

class _DataDebugScreen extends StatefulWidget {
  const _DataDebugScreen();

  @override
  State<_DataDebugScreen> createState() => _DataDebugScreenState();
}

class _DataDebugScreenState extends State<_DataDebugScreen> {
  WijitData? _data;
  String _status = 'Opening local WAL SQLite database...';
  int _reminderCount = 0;
  int _noteCount = 0;
  int _deferredCount = 0;
  int _quietAppCount = 0;
  String _corner = '-';

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _data?.close();
    super.dispose();
  }

  Future<void> _init() async {
    final db = await openLocalWijitDatabase();
    final data = WijitData.fromDatabase(db);
    await data.seedDefaultsIfFirstRun(DateTime.now());
    _data = data;
    await _reload('Loaded local WAL SQLite database.');
  }

  Future<void> _reload(String message) async {
    final data = _data;
    if (data == null) return;
    final reminders = await data.reminders.getAll();
    final notes = await data.notes.getAll();
    final deferred = await data.deferredQueue.countPending();
    final quiet = await data.quietApps.getAll();
    final settings = await data.settings.getSettings();
    if (!mounted) return;
    setState(() {
      _status = message;
      _reminderCount = reminders.length;
      _noteCount = notes.length;
      _deferredCount = deferred;
      _quietAppCount = quiet.length;
      _corner = settings.overlayCorner.name;
    });
  }

  Future<void> _writeSample() async {
    final data = _data;
    if (data == null) return;
    final now = DateTime.now();
    await data.notes.create(
      NoteDraft(
        title: 'Restart test @ ${now.hour}:${now.minute}:${now.second}',
        content: 'Written via tool/data_debug.dart',
        createdAt: now,
      ),
    );
    await data.deferredQueue.enqueue(
      DeferredNudgeDraft(
        reminderId: 1,
        title: 'Water',
        reason: SuppressionReason.game,
        queuedAt: now,
      ),
    );
    await data.quietApps.add(
      QuietApp(
        packageName: 'com.mobile.legends',
        displayName: 'Mobile Legends',
        addedAt: now,
      ),
    );
    final current = await data.settings.getSettings();
    final flipped = current.overlayCorner == OverlayCorner.bottomRight
        ? OverlayCorner.bottomLeft
        : OverlayCorner.bottomRight;
    await data.settings.saveSettings(current.copyWith(overlayCorner: flipped));
    await _reload('Saved note + deferred nudge + quiet app + flipped corner.');
  }

  Future<void> _clearAll() async {
    final data = _data;
    if (data == null) return;
    await data.clearAllLocalData();
    await _reload('Cleared all local data.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WIJIT Data Persistence Probe')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_status),
            const SizedBox(height: 16),
            Text('Reminders: $_reminderCount'),
            Text('Notes: $_noteCount'),
            Text('Deferred nudges: $_deferredCount'),
            Text('Quiet apps: $_quietAppCount'),
            Text('Overlay corner setting: $_corner'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _writeSample,
              child: const Text('Write test records'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _reload('Reloaded from disk.'),
              child: const Text('Reload'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _clearAll,
              child: const Text('Clear all local data'),
            ),
          ],
        ),
      ),
    );
  }
}
