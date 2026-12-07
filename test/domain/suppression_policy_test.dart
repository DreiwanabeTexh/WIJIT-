import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/suppression_policy.dart';
import 'package:wijit/platform/context_snapshot.dart';

/// A phone that is known to be free, with any fact overridden.
ContextSnapshot facts({
  String? foregroundPackage = 'com.example.notes',
  bool? game = false,
  bool? video = false,
  bool? call = false,
  bool? dnd = false,
}) =>
    ContextSnapshot(
      foregroundPackage: foregroundPackage,
      isGameLikely: game,
      isFullscreenLandscapeVideo: video,
      isInCall: call,
      isDnd: dnd,
    );

SuppressionReason? soft(ContextSnapshot snapshot, {Set<String> quiet = const {}}) =>
    suppressionReason(
      snapshot: snapshot,
      priority: ReminderPriority.soft,
      quietApps: quiet,
    );

void main() {
  group('soft nudge, known facts (US1 scenarios 1, 2, 4)', () {
    test('a free phone shows the nudge', () {
      expect(soft(facts()), isNull);
    });

    final busyCases = <String, (ContextSnapshot, SuppressionReason)>{
      'game': (facts(game: true), SuppressionReason.game),
      'fullscreen video': (facts(video: true), SuppressionReason.fullscreenVideo),
      'call': (facts(call: true), SuppressionReason.call),
      'DND': (facts(dnd: true), SuppressionReason.dnd),
    };
    busyCases.forEach((name, c) {
      test('$name holds it with reason ${c.$2.name}', () {
        expect(soft(c.$1), c.$2);
      });
    });
  });
}
