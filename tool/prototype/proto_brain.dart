// PROTOTYPE ONLY (tool/prototype/). A tiny stand-in for OJO's real brain (Dev 2) so the
// "no soft nudges during a game" idea can be SEEN. Not the real logic: Dev 2's suppression
// policy, state machine and queue replace this.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wijit/platform/context_gate.dart';
import 'package:wijit/platform/overlay_request.dart';

enum NudgeKind {
  /// Wellness nudge (water, stretch): held back while the user is busy.
  soft,

  /// Medication / alarm / event: never held back by the game gate.
  hard,
}

class DemoNudge {
  const DemoNudge(this.id, this.text, this.kind);

  final String id;
  final String text;
  final NudgeKind kind;

  @override
  bool operator ==(Object other) => other is DemoNudge && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class ProtoBrain extends ChangeNotifier {
  ProtoBrain(this._gate) {
    _events = _gate.overlayEvents.listen((_) => _showNextHeld());
  }

  final ContextGate _gate;
  late final StreamSubscription<Object?> _events;

  /// Pretend a game is in the foreground (the real app learns this from the context gate).
  bool gameMode = false;

  /// Soft nudges held back while in game mode.
  final List<DemoNudge> held = [];

  /// What OJO just did, newest first.
  final List<String> log = [];

  void _note(String line) {
    log.insert(0, line);
    if (log.length > 20) log.removeLast();
    notifyListeners();
  }

  Future<void> nudge(DemoNudge n) async {
    if (gameMode && n.kind == NudgeKind.soft) {
      held.add(n);
      _note('Held back (game running): ${n.text}');
      return;
    }
    await _show(n);
  }

  Future<void> setGameMode(bool on) async {
    gameMode = on;
    _note(on ? 'Game mode ON: soft nudges will be held back' : 'Game mode OFF');
    if (!on) await _showNextHeld();
  }

  Future<void> _showNextHeld() async {
    if (gameMode || held.isEmpty) return;
    final next = held.removeAt(0);
    _note('Game over, showing held nudge: ${next.text}');
    await _show(next);
  }

  Future<void> _show(DemoNudge n) async {
    try {
      await _gate.showOverlay(OverlayRequest(
        pose: n.kind == NudgeKind.hard ? 'talk' : 'peek',
        text: n.text,
        actionLabel: n.kind == NudgeKind.hard ? 'Got it' : 'In a bit',
        corner: OverlayCorner.bottomLeft,
      ));
      _note('OJO says: ${n.text}');
    } on PlatformException catch (e) {
      _note(e.code == 'no_overlay_permission'
          ? 'Could not show OJO: the "Display over other apps" permission is off (see Settings)'
          : 'Could not show OJO (${e.code})');
    }
  }

  @override
  void dispose() {
    _events.cancel();
    super.dispose();
  }
}
