import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Keep the overlay (spec 005) and background (spec 011) entrypoints, which run
// on other FlutterEngines, in release builds.
import 'app_data.dart';
import 'background/background_entrypoint.dart'; // ignore: unused_import
import 'data/wijit_data.dart';
import 'domain/clock.dart';
import 'overlay/overlay_entrypoint.dart'; // ignore: unused_import
import 'platform/alarm_scheduler.dart';
import 'platform/context_gate.dart';
import 'platform/installed_apps.dart';
import 'platform/method_channel_alarm_scheduler.dart';
import 'platform/method_channel_context_gate.dart';
import 'platform/method_channel_installed_apps.dart';
import 'ui/app/app_controller.dart';
import 'ui/app/ui_prefs.dart';
import 'ui/screens/app_drawer.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/onboarding/onboarding_flow.dart';
import 'ui/theme/wj_theme.dart';
import 'ui/widgets/wj_widgets.dart';

/// Kept for the life of the app so its alarm listener stays attached (see [openAppData]).
AppData? appData;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

/// Opens the shared database (seeding defaults on the first run and re-arming
/// stored hard alarms and medication doses). Never blocks the first frame.
Future<WijitData?> _openRealData() async {
  final data = await openAppData();
  appData = data;
  return data?.data;
}

/// Graded hierarchy: MyApp -> MaterialApp -> MyHomePage -> Scaffold.
///
/// Every dependency defaults to the real Android bridge; tests pass fakes.
class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.gate,
    this.prefsStore,
    this.openData,
    this.alarmScheduler,
    this.installedApps,
    this.clock = const SystemClock(),
  });

  final ContextGate? gate;
  final PrefsStore? prefsStore;
  final Future<WijitData?> Function()? openData;
  final AlarmScheduler? alarmScheduler;
  final InstalledApps? installedApps;
  final Clock clock;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  AppController? _app;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final prefs = await UiPrefs.load(widget.prefsStore ?? FilePrefsStore());
    if (!mounted) return;
    final app = AppController(
      gate: widget.gate ?? MethodChannelContextGate(),
      prefs: prefs,
      alarmScheduler: widget.alarmScheduler ?? MethodChannelAlarmScheduler(),
      installedApps: widget.installedApps ?? MethodChannelInstalledApps(),
      clock: widget.clock,
    );
    setState(() => _app = app);
    // Not awaited by the first screen: storage opens in the background.
    unawaited((widget.openData ?? _openRealData)().then(app.attach));
  }

  @override
  void dispose() {
    _app?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = _app;
    MaterialApp material(bool dark) => MaterialApp(
      title: 'WIJIT',
      debugShowCheckedModeBanner: false,
      theme: buildWjTheme(WjColors.light),
      darkTheme: buildWjTheme(WjColors.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: MyHomePage(title: 'WIJIT', ready: app != null),
    );
    if (app == null) return material(false);
    return ListenableBuilder(
      listenable: app.prefs,
      builder: (context, _) =>
          AppScope(controller: app, child: material(app.prefs.dark)),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title, this.ready = true});

  final String title;

  /// False for the first moment while preferences load (a plain purple splash).
  final bool ready;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.ready && !_started) {
      _started = true;
      final app = AppScope.read(context);
      app.permissions.refresh(); // reads only; never requests
      app.refreshBackground();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from system settings (or anywhere): re-check permissions and the queue.
    if (state == AppLifecycleState.resumed && widget.ready) {
      AppScope.read(context).onResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    if (!widget.ready) {
      return const Scaffold(
        backgroundColor: WjColors.purple,
        body: Center(child: Wordmark(white: true, height: 88)),
      );
    }
    final app = AppScope.of(context);
    final home = app.prefs.onboarded;
    // The lecture's Scaffold slots: drawer, body, floatingActionButton and
    // bottomNavigationBar (each screen draws its own title row as the app bar).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: c.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.bg,
        drawer: home ? const WjDrawer() : null,
        drawerScrimColor: WjColors.night.withValues(alpha: .35),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: home
              ? const HomeShell(key: ValueKey('home'))
              : const OnboardingFlow(key: ValueKey('onboarding')),
        ),
        floatingActionButton: home ? homeFab(context, app) : null,
        bottomNavigationBar: home ? const WjBottomNav() : null,
      ),
    );
  }
}
