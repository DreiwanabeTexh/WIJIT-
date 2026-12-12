import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/background/demo_trigger.dart';
import 'package:wijit/platform/overlay_request.dart';

/// Exp build only: the video team fires a real OJO bubble on cue from the PC
/// (adb broadcast), built by the same code as the genuine ones.
void main() {
  final day = DateTime(2026, 12, 12, 15);
  late DemoTrigger demo;

  setUp(() => demo = DemoTrigger(Random(1)));

  OverlayRequest req(Map<String, String> args, [DateTime? now]) =>
      demo.requestFor(args, now ?? day)!;

  test('water looks like a real water peek: a water line, cup, On it!', () {
    final r = req({'what': 'water'});
    expect(r.prop, 'cup');
    expect(r.actionLabel, 'On it!');
    expect(r.text, isNotEmpty);
    expect(r.stage, isNull, reason: 'a corner peek unless a stage is asked');
  });

  test('screen time holds the phone and says In a bit', () {
    final r = req({'what': 'screen'});
    expect(r.prop, 'phone');
    expect(r.actionLabel, 'In a bit');
  });

  test('text replaces the line; stage and corner are passed on', () {
    final r = req({
      'what': 'stretch',
      'text': 'Stand up, bes!',
      'stage': 'walk',
      'corner': 'bottomLeft',
    });
    expect(r.text, 'Stand up, bes!');
    expect(r.stage, 'walk');
    expect(r.corner, OverlayCorner.bottomLeft);
  });

  test('stage=mix picks a stage like Peek spots: Mix', () {
    final stages = {
      for (var i = 0; i < 30; i++) req({'what': 'water', 'stage': 'mix'}).stage,
    };
    expect(stages.length, greaterThan(1));
  });

  test('welcome back after a game is happy', () {
    expect(req({'what': 'stretch', 'welcome': 'true'}).pose, 'happy');
  });

  test('at night OJO is sleepy', () {
    expect(req({'what': 'water'}, DateTime(2026, 12, 12, 22)).pose, 'sleepy');
  });

  test('a chat is one of the real chats', () {
    final r = req({'what': 'chat'});
    expect(r.text, isNotEmpty);
    expect(r.actionLabel, isNotEmpty);
  });

  test('a heads-up reads like the real one', () {
    final r = req({
      'what': 'headsup',
      'title': 'Group call: video edit',
      'in': '30',
      'type': 'event',
    });
    expect(r.text, 'Group call: video edit in 30 min 📅');
    expect(r.actionLabel, 'Got it!');
    final med = req({
      'what': 'headsup',
      'title': 'Losartan 50 mg',
      'in': '60',
      'type': 'med',
    });
    expect(med.text, 'Losartan 50 mg in 1 h 💊');
  });

  test('say shows any line with its own button', () {
    final r = req({'what': 'say', 'text': 'Hi from OJO!', 'button': 'Hello'});
    expect(r.text, 'Hi from OJO!');
    expect(r.actionLabel, 'Hello');
  });

  test('unknown or missing what shows nothing', () {
    expect(demo.requestFor({'what': 'dance'}, day), isNull);
    expect(demo.requestFor({}, day), isNull);
    expect(demo.requestFor({'what': 'say'}, day), isNull, reason: 'no text');
  });
}
