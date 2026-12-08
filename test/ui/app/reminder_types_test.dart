import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/ojo_dialogue.dart';
import 'package:wijit/ui/app/reminder_types.dart';
import 'package:wijit/ui/widgets/ojo.dart';
import 'package:wijit/ui/widgets/ojo_puppet_parts.dart';

void main() {
  // Water keeps its first peek line: test/widget_test.dart pins it.
  const fromDomain = [WjType.stretch, WjType.screen, WjType.bedtime];

  group(
    'previews read OJO\'s real dialogue (lib/domain/ojo_dialogue.dart)',
    () {
      test('each tone shows a line from the matching domain pool', () {
        for (final type in fromDomain) {
          final kind = type.kind;
          final info = type.info;
          expect(
            OjoDialogue.dayLines[kind],
            contains(info.lines[OjoTone.cheerful]),
            reason: '${type.name} cheerful',
          );
          expect(
            OjoDialogue.nightLines[kind],
            contains(info.lines[OjoTone.chill]),
            reason: '${type.name} chill is calm (D27)',
          );
          expect(
            OjoDialogue.minimalLines[kind],
            contains(info.lines[OjoTone.minimal]),
            reason: '${type.name} minimal',
          );
        }
      });

      test('the quick-pick lines are the domain lines, in order', () {
        for (final type in fromDomain) {
          expect(type.info.presets, OjoDialogue.dayLines[type.kind]);
        }
      });

      test('every type still has a line for every tone and some presets', () {
        for (final type in WjType.values) {
          for (final tone in OjoTone.values) {
            expect(type.info.lines[tone], isNotEmpty, reason: type.name);
          }
          expect(type.info.presets, isNotEmpty, reason: type.name);
        }
      });
    },
  );

  group('each type is paired with a fitting pose', () {
    test('bedtime sleeps, a spoken nudge talks, good news waves', () {
      expect(WjType.bedtime.info.pose, OjoPose.sleep);
      expect(WjType.screen.info.pose, OjoPose.talk);
      expect(WjType.meds.info.pose, OjoPose.talk);
      expect(WjType.stretch.info.pose, OjoPose.wave);
      expect(WjType.alarm.info.pose, OjoPose.wave);
      expect(WjType.birthday.info.pose, OjoPose.wave);
    });

    test('water talks with Dev 2 water lines', () {
      expect(WjType.water.info.pose, OjoPose.talk);
      expect(
        OjoDialogue.dayLines[ReminderKind.water],
        contains(WjType.water.info.lines[OjoTone.cheerful]),
      );
    });
  });

  test('ReminderKind is what the dialogue is keyed by', () {
    expect(WjType.screen.kind, ReminderKind.screenTime);
  });

  test(
    'water reminders hold the cup, screen time the phone, the rest nothing',
    () {
      expect(WjType.water.prop, PuppetProp.cup);
      expect(WjType.screen.prop, PuppetProp.phone);
      for (final t in WjType.values.where(
        (t) => t != WjType.water && t != WjType.screen,
      )) {
        expect(t.prop, isNull, reason: t.name);
      }
    },
  );
}
