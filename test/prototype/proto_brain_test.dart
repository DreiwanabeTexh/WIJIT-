import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/fake_context_gate.dart';
import 'package:wijit/platform/overlay_event.dart';

import '../../tool/prototype/proto_brain.dart';

class _RefusingGate extends FakeContextGate {
  _RefusingGate() : super(const []);

  @override
  Future<void> showOverlay(request) async =>
      throw PlatformException(code: 'no_overlay_permission');
}

const water = DemoNudge('water', 'Had some water lately?', NudgeKind.soft);
const stretch = DemoNudge('stretch', 'Time to stretch!', NudgeKind.soft);
const meds = DemoNudge('meds', 'Time for your medicine.', NudgeKind.hard);

void main() {
  late FakeContextGate gate;
  late ProtoBrain brain;

  setUp(() {
    gate = FakeContextGate(const []);
    brain = ProtoBrain(gate);
  });
  tearDown(() => brain.dispose());

  test('outside game mode a nudge is shown at once', () async {
    await brain.nudge(water);
    expect(gate.shownRequests.single.text, water.text);
    expect(brain.held, isEmpty);
  });

  test('in game mode a SOFT nudge is held back, not shown', () async {
    await brain.setGameMode(true);
    await brain.nudge(water);
    expect(gate.shownRequests, isEmpty);
    expect(brain.held, [water]);
  });

  test('in game mode a HARD reminder is still shown', () async {
    await brain.setGameMode(true);
    await brain.nudge(meds);
    expect(gate.shownRequests.single.text, meds.text);
    expect(brain.held, isEmpty);
  });

  test('leaving game mode shows the first held nudge, the rest as each bubble ends',
      () async {
    await brain.setGameMode(true);
    await brain.nudge(water);
    await brain.nudge(stretch);
    await brain.setGameMode(false);
    expect(gate.shownRequests.map((r) => r.text), [water.text]);
    expect(brain.held, [stretch]);

    gate.emitOverlayEvent(OverlayEvent.retracted);
    await Future<void>.delayed(Duration.zero);
    expect(gate.shownRequests.map((r) => r.text), [water.text, stretch.text]);
    expect(brain.held, isEmpty);
  });

  test('turning game mode on again does not resurface anything', () async {
    await brain.setGameMode(true);
    await brain.nudge(water);
    gate.emitOverlayEvent(OverlayEvent.retracted);
    await Future<void>.delayed(Duration.zero);
    expect(gate.shownRequests, isEmpty);
    expect(brain.held, [water]);
  });

  test('a refused show (no permission) is logged and does not crash', () async {
    final refusing = ProtoBrain(_RefusingGate());
    await refusing.nudge(water);
    expect(refusing.log.first, contains('permission'));
    refusing.dispose();
  });

  test('every action is written to the activity log, newest first', () async {
    await brain.setGameMode(true);
    await brain.nudge(water);
    expect(brain.log.first, contains('Held back'));
  });
}
