// DEV-ONLY check for spec 013. Not shipped (lives outside lib/).
// Run: flutter run -d <device-id> -t tool/apps_debug.dart
// Prints only counts and yes/no spot checks as `APPS_CHECK ...` (never app names).
import 'package:flutter/material.dart';
import 'package:wijit/platform/method_channel_installed_apps.dart';

void main() => runApp(const _Check());

class _Check extends StatefulWidget {
  const _Check();

  @override
  State<_Check> createState() => _CheckState();
}

class _CheckState extends State<_Check> {
  String _summary = 'checking...';

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final sw = Stopwatch()..start();
    final apps = await MethodChannelInstalledApps().launchableApps();
    final ms = sw.elapsedMilliseconds;

    final packages = apps.map((a) => a.packageName).toList();
    final labels = apps.map((a) => a.label.toLowerCase()).toList();
    final sorted = [...labels]..sort();
    final games = apps.where((a) => a.isGameLikely == true).length;
    final unknown = apps.where((a) => a.isGameLikely == null).length;
    final lines = <String>[
      'count=${apps.length}',
      'took=${ms}ms',
      'unique=${packages.toSet().length == packages.length}',
      'sortedByName=${_sameOrder(labels, sorted)}',
      'containsSettings=${packages.contains("com.android.settings")}',
      'containsWijit=${packages.contains("com.wijit.wijit")}',
      'roblox=${packages.contains("com.roblox.client")} marked=${apps.where((a) => a.packageName == "com.roblox.client").map((a) => a.isGameLikely).join()}',
      'settingsMarked=${apps.where((a) => a.packageName == "com.android.settings").map((a) => a.isGameLikely).join()}',
      'gamesMarked=$games unknownMark=$unknown',
    ];
    for (final l in lines) {
      debugPrint('APPS_CHECK $l');
    }
    if (mounted) setState(() => _summary = lines.join('\n'));
  }

  bool _sameOrder(List<String> a, List<String> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Installed apps check')),
          body: Padding(padding: const EdgeInsets.all(16), child: Text(_summary)),
        ),
      );
}
