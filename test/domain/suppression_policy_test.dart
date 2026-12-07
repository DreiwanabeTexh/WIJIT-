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
}) => ContextSnapshot(
  foregroundPackage: foregroundPackage,
  isGameLikely: game,
  isFullscreenLandscapeVideo: video,
  isInCall: call,
  isDnd: dnd,
);

SuppressionReason? soft(
  ContextSnapshot snapshot, {
  Set<String> quiet = const {},
}) => suppressionReason(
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
      'fullscreen video': (
        facts(video: true),
        SuppressionReason.fullscreenVideo,
      ),
      'call': (facts(call: true), SuppressionReason.call),
      'DND': (facts(dnd: true), SuppressionReason.dnd),
    };
    busyCases.forEach((name, c) {
      test('$name holds it with reason ${c.$2.name}', () {
        expect(soft(c.$1), c.$2);
      });
    });
  });

  group('Quiet Apps (US1 scenario 3, D4)', () {
    test('a Quiet App in the foreground holds it with reason quietApp', () {
      expect(
        soft(
          facts(foregroundPackage: 'com.example.reader'),
          quiet: {'com.example.reader'},
        ),
        SuppressionReason.quietApp,
      );
    });

    test('an app not on the list shows it', () {
      expect(soft(facts(), quiet: {'com.example.reader'}), isNull);
    });

    test('an empty list never holds', () {
      expect(soft(facts(), quiet: {}), isNull);
    });
  });

  group('unknown facts (US1 scenarios 5-7, D3)', () {
    test('unknown game shows it', () {
      expect(soft(facts(game: null)), isNull);
    });

    test('unknown fullscreen video shows it', () {
      expect(soft(facts(video: null)), isNull);
    });

    test('unknown call holds it with reason call', () {
      expect(soft(facts(call: null)), SuppressionReason.call);
    });

    test('unknown DND holds it with reason dnd', () {
      expect(soft(facts(dnd: null)), SuppressionReason.dnd);
    });

    test('unknown foreground app never matches Quiet Apps', () {
      expect(
        soft(facts(foregroundPackage: null), quiet: {'com.example.reader'}),
        isNull,
      );
    });

    test('every fact unknown holds it with reason call', () {
      expect(soft(const ContextSnapshot.unavailable()), SuppressionReason.call);
    });
  });

  group('hard reminders (FR-004, D9)', () {
    test('always show, even with every fact busy and a Quiet App open', () {
      expect(
        suppressionReason(
          snapshot: facts(
            foregroundPackage: 'com.example.reader',
            game: true,
            video: true,
            call: true,
            dnd: true,
          ),
          priority: ReminderPriority.hard,
          quietApps: {'com.example.reader'},
        ),
        isNull,
      );
    });

    test('always show when every fact is unknown', () {
      expect(
        suppressionReason(
          snapshot: const ContextSnapshot.unavailable(),
          priority: ReminderPriority.hard,
          quietApps: const {},
        ),
        isNull,
      );
    });
  });

  group(
    'several reasons at once use the order call, DND, game, video, quiet app (FR-005)',
    () {
      final orderCases = <String, (ContextSnapshot, SuppressionReason)>{
        'call beats DND and game': (
          facts(call: true, dnd: true, game: true),
          SuppressionReason.call,
        ),
        'DND beats game': (facts(dnd: true, game: true), SuppressionReason.dnd),
        'game beats video': (
          facts(game: true, video: true),
          SuppressionReason.game,
        ),
        'video beats quiet app': (
          facts(foregroundPackage: 'com.example.reader', video: true),
          SuppressionReason.fullscreenVideo,
        ),
      };
      orderCases.forEach((name, c) {
        test(name, () {
          expect(soft(c.$1, quiet: {'com.example.reader'}), c.$2);
        });
      });
    },
  );
}
