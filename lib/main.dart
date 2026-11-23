import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Keep the overlay (spec 005) and background (spec 011) entrypoints, which run
// on other FlutterEngines, in release builds.
import 'app_data.dart';
import 'background/background_entrypoint.dart'; // ignore: unused_import
import 'overlay/ojo_poses.dart';
import 'overlay/overlay_entrypoint.dart'; // ignore: unused_import
import 'platform/context_gate.dart';
import 'platform/method_channel_context_gate.dart';
import 'platform/overlay_event.dart';
import 'platform/overlay_request.dart';
import 'ui/onboarding/permission_screens.dart';
import 'ui/onboarding/permission_view_model.dart';

/// Kept for the life of the app so its alarm listener stays attached (see [openAppData]).
AppData? appData;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
  // Not awaited: the first screen never waits on storage. Opens the shared database, seeds the
  // defaults on the first run, and re-arms stored hard alarms and medication doses.
  openAppData().then((data) => appData = data);
}

/// Graded hierarchy: MyApp -> MaterialApp -> MyHomePage -> Scaffold.
///
/// Minimal shell (spec 009): the real Sanctuary hub is spec 007 and replaces
/// the body of [MyHomePage]; the [gate] wiring and the permission flow stay.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.gate});

  /// Defaults to the real Android bridge; tests pass a `FakeContextGate`.
  final ContextGate? gate;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WIJIT',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MyHomePage(title: 'WIJIT', gate: gate),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title, this.gate});

  final String title;
  final ContextGate? gate;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  late final ContextGate _gate;
  late final PermissionViewModel _permissions;
  StreamSubscription<OverlayEvent>? _events;
  String? _lastBubble;
  bool _background = false;

  /// Debug builds only: the pose picked with the chips (null = the default poses).
  String? _debugPose;

  @override
  void initState() {
    super.initState();
    _gate = widget.gate ?? MethodChannelContextGate();
    _permissions = PermissionViewModel(_gate);
    _permissions.refresh(); // reads only; never requests
    _refreshBackground();
    WidgetsBinding.instance.addObserver(this);
    _events = _gate.overlayEvents.listen((e) {
      if (!mounted) return;
      setState(() {
        _lastBubble = switch (e) {
          OverlayEvent.actionTapped => 'you tapped the button',
          OverlayEvent.retracted => 'it left on its own',
        };
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _events?.cancel();
    _permissions.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from system settings (or anywhere): re-check both permissions.
    if (state == AppLifecycleState.resumed) {
      _permissions.onResumed();
      _refreshBackground();
    }
  }

  Future<void> _refreshBackground() async {
    final running = await _gate.isBackgroundRunning();
    if (mounted) setState(() => _background = running);
  }

  Future<void> _setBackground(bool on) async {
    try {
      if (on) {
        await _gate.startBackground();
      } else {
        await _gate.stopBackground();
      }
      if (mounted) setState(() => _background = on);
    } on PlatformException {
      _say(on ? 'Could not start background mode.' : 'Could not stop it.');
    }
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showOjo() async {
    if (!_permissions.canShowOverlay) {
      _say('OJO needs "Display over other apps" to appear. '
          'Tap it in the list above to turn it on.');
      return;
    }
    try {
      await _gate.showOverlay(OverlayRequest(
        pose: _debugPose ?? nudgePose,
        text: 'Had some water lately?',
        actionLabel: 'In a bit',
        corner: OverlayCorner.bottomLeft,
      ));
      _say('OJO is peeking in. Switch to another app to see it.');
    } on PlatformException catch (e) {
      _say(e.code == 'no_overlay_permission'
          ? 'OJO needs "Display over other apps" to appear.'
          : 'Could not show OJO.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          // OJO's picture: provisional art (assets/ojo/), replaced by Assets 2 under the same names.
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            child: Center(
              child: Image.asset(
                assetForPose(_debugPose ?? restingPose),
                height: 112,
                errorBuilder: (context, error, stack) => const SizedBox(height: 112),
              ),
            ),
          ),
          PermissionsSection(viewModel: _permissions),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: FilledButton(
              onPressed: _showOjo,
              child: const Text('Show OJO'),
            ),
          ),
          if (kDebugMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Debug: pose for the header and the bubble',
                      style: Theme.of(context).textTheme.bodySmall),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final pose in ojoPoses)
                        ChoiceChip(
                          label: Text(pose),
                          selected: _debugPose == pose,
                          onSelected: (on) => setState(() => _debugPose = on ? pose : null),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          SwitchListTile(
            title: const Text('Keep OJO running in the background'),
            subtitle: const Text(
              'So OJO can still peek in after you close the app. A small '
              'notification shows while it is on. You can turn it off any time.',
            ),
            value: _background,
            onChanged: _setBackground,
          ),
          if (_lastBubble != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Last bubble: $_lastBubble'),
            ),
        ],
      ),
    );
  }
}
