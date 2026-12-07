import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/ojo_dialogue.dart';
import 'package:wijit/domain/ojo_state_machine.dart';
import 'package:wijit/platform/overlay_request.dart';

final day = DateTime(2026, 12, 8, 10);
final night = DateTime(2026, 12, 8, 22);
const corner = OverlayCorner.bottomRight;

OjoNudge nudge(ReminderKind kind, {String title = 'x', bool welcomeBack = false}) =>
    OjoNudge(reminderId: 1, kind: kind, title: title, welcomeBack: welcomeBack);

const lineKinds = [
  ReminderKind.water,
  ReminderKind.stretch,
  ReminderKind.bedtime,
  ReminderKind.screenTime,
];

void main() {
  late OjoDialogue dialogue;
  setUp(() => dialogue = OjoDialogue(Random(1)));

  group('a line for every soft type (US3 scenarios 1, 7, FR-014, FR-018)', () {
    for (final kind in lineKinds) {
      test('${kind.name} by day comes from its day lines', () {
        final text = dialogue.bubbleFor(nudge(kind), day, corner).text;
        expect(OjoDialogue.dayLines[kind], contains(text));
      });

      test('${kind.name} at night comes from its night lines', () {
        final text = dialogue.bubbleFor(nudge(kind), night, corner).text;
        expect(OjoDialogue.nightLines[kind], contains(text));
      });
    }

    for (final kind in [ReminderKind.water, ReminderKind.stretch, ReminderKind.bedtime]) {
      test('${kind.name} after being busy comes from its welcome-back lines', () {
        final text =
            dialogue.bubbleFor(nudge(kind, welcomeBack: true), day, corner).text;
        expect(OjoDialogue.welcomeBackLines[kind], contains(text));
      });
    }

    test('every pool has 2-3 non-empty lines', () {
      for (final pools in [
        OjoDialogue.dayLines,
        OjoDialogue.nightLines,
        OjoDialogue.welcomeBackLines,
      ]) {
        for (final lines in pools.values) {
          expect(lines.length, inInclusiveRange(2, 3));
          expect(lines.every((l) => l.trim().isNotEmpty), isTrue);
        }
      }
    });

    test('a custom reminder says the title the user typed', () {
      final text = dialogue
          .bubbleFor(nudge(ReminderKind.custom, title: 'Feed the cat'), day, corner)
          .text;
      expect(text, 'Feed the cat');
    });
  });

  group('variety (US3 scenarios 2-3, FR-015)', () {
    List<String> picks(OjoDialogue d, ReminderKind kind, int n) => [
      for (var i = 0; i < n; i++) d.bubbleFor(nudge(kind), day, corner).text,
    ];

    test('the same seed gives the same lines', () {
      expect(
        picks(OjoDialogue(Random(7)), ReminderKind.water, 10),
        picks(OjoDialogue(Random(7)), ReminderKind.water, 10),
      );
    });

    for (final kind in lineKinds) {
      test('${kind.name} never shows the same line twice in a row', () {
        final lines = picks(dialogue, kind, 50);
        for (var i = 1; i < lines.length; i++) {
          expect(lines[i], isNot(lines[i - 1]), reason: 'pick $i repeated');
        }
      });
    }

    test('no repeat across day and night for the same type', () {
      // Bedtime uses the same lines at any hour, so the switch must not repeat either.
      for (var i = 0; i < 20; i++) {
        final a = dialogue.bubbleFor(nudge(ReminderKind.bedtime), day, corner).text;
        final b = dialogue.bubbleFor(nudge(ReminderKind.bedtime), night, corner).text;
        expect(b, isNot(a));
      }
    });
  });
}
