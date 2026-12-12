// Entrypoint run by the HEADLESS FlutterEngine inside the foreground service
// (spec 011). `lib/main.dart` imports this library so the entrypoint survives
// release tree-shaking.
//
// OJO's brain (Dev 2, spec 006: scheduler, suppression policy, state machine,
// queue) runs here while background mode is on, checking every 30 s. The
// `nudgeIn` demo bubble below is a development aid only (tool/background_debug.dart).
import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app_data.dart';
import 'brain_runner.dart';
import 'demo_trigger.dart';
import '../platform/context_gate.dart';
import '../platform/method_channel_context_gate.dart';
import '../platform/overlay_request.dart';

/// Private channel between the service and this headless engine.
/// Native -> Dart: `nudgeIn` (seconds, debug only) and `demo` (video demos,
/// experimental build only: see [DemoTrigger]). Dart -> native: `ready`.
const _backgroundChannel = MethodChannel('com.wijit/background');

/// Kept for the life of the service so its alarm listener stays attached.
AppData? _backgroundData;

/// OJO's brain loop, kept for the life of the service.
BrainRunner? _brain;

@pragma('vm:entry-point')
void backgroundMain() {
  WidgetsFlutterBinding.ensureInitialized();
  final gate = MethodChannelContextGate();
  final nudger = DemoNudger(gate);
  final demo = DemoTrigger(Random());

  _backgroundChannel.setMethodCallHandler((call) async {
    if (call.method == 'nudgeIn' && call.arguments is int) {
      nudger.nudgeIn(Duration(seconds: call.arguments as int));
    } else if (call.method == 'demo' && call.arguments is Map) {
      final args = {
        for (final e in (call.arguments as Map).entries)
          '${e.key}': '${e.value}',
      };
      debugPrint(await demo.fire(gate, args, DateTime.now()));
    }
    return null;
  });
  gate.overlayEvents.listen((e) => debugPrint('BG_OVERLAY_EVENT ${e.name}'));

  // Same shared start-up as the app: open the database, re-arm alarms and doses. Not awaited so
  // the service is ready for native right away; a storage failure only logs.
  openAppData().then((data) async {
    _backgroundData = data;
    debugPrint('BG_DATA ${_backgroundData == null ? 'unavailable' : 'ready'}');
    if (data == null) return; // no storage, no reminders to decide about
    final runner = BrainRunner.forBrain(
      buildOjoBrain(data: data.data, gate: gate),
    );
    _brain = runner;
    try {
      await runner.start();
      debugPrint('BG_BRAIN_STARTED every ${_brain?.interval.inSeconds} s');
    } catch (e) {
      debugPrint('BG_BRAIN_START_FAILED ${e.runtimeType}');
    }
  });

  // Tell native the handler exists, so it can send anything that was waiting.
  _backgroundChannel.invokeMethod<void>('ready');
  debugPrint('BG_READY');
}

/// Development aid: shows one bubble after a delay so the background chain
/// (service -> Dart -> overlay) can be proven with the app closed. Real
/// reminders come from OJO's brain ([BrainRunner]), not from this class.
class DemoNudger {
  DemoNudger(this._gate);

  final ContextGate _gate;
  Timer? _timer;

  /// Replaces any pending nudge.
  void nudgeIn(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, _fire);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _fire() async {
    _timer = null;
    try {
      await _gate.showOverlay(
        const OverlayRequest(
          pose: 'peek',
          text: 'OJO is still watching, even with the app closed.',
          actionLabel: 'Nice',
          corner: OverlayCorner.bottomRight,
        ),
      );
      debugPrint('BG_NUDGE_SHOWN');
    } on PlatformException catch (e) {
      debugPrint('BG_NUDGE_REFUSED ${e.code}');
    }
  }
}
