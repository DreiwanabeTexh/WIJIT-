import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/data/models/deferred_nudge.dart';
import 'package:wijit/data/models/reminder.dart';
import 'package:wijit/domain/suppression_policy.dart';
import 'package:wijit/platform/context_snapshot.dart';
import 'package:wijit/platform/nudge_settings.dart';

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

  group("the user's switches (task A)", () {
    NudgeSettings settings({
      bool gate = true,
      bool game = true,
      bool video = true,
      bool call = true,
      bool dnd = true,
    }) => NudgeSettings(
      gamingGate: gate,
      suppressWhenGaming: game,
      suppressWhenVideo: video,
      suppressWhenCall: call,
      suppressWhenDnd: dnd,
      tone: NudgeTone.cheerful,
    );

    SuppressionReason? withSettings(
      ContextSnapshot snapshot,
      NudgeSettings s, {
      Set<String> quiet = const {},
    }) => suppressionReason(
      snapshot: snapshot,
      priority: ReminderPriority.soft,
      quietApps: quiet,
      settings: s,
    );

    test('game switch off: a game no longer holds the nudge', () {
      expect(withSettings(facts(game: true), settings(game: false)), isNull);
    });

    test('video switch off: fullscreen video no longer holds it', () {
      expect(withSettings(facts(video: true), settings(video: false)), isNull);
    });

    test('call switch off: a call no longer holds it, known or unknown', () {
      expect(withSettings(facts(call: true), settings(call: false)), isNull);
      expect(withSettings(facts(call: null), settings(call: false)), isNull);
    });

    test('DND switch off: DND no longer holds it, known or unknown', () {
      expect(withSettings(facts(dnd: true), settings(dnd: false)), isNull);
      expect(withSettings(facts(dnd: null), settings(dnd: false)), isNull);
    });

    test('one switch off leaves the others working', () {
      expect(
        withSettings(facts(game: true, call: true), settings(call: false)),
        SuppressionReason.game,
      );
    });

    test('Gaming Gate off: game, call and DND all shown', () {
      expect(
        withSettings(
          facts(game: true, video: true, call: true, dnd: true),
          settings(gate: false),
        ),
        isNull,
      );
    });

    test('Gaming Gate off: a Quiet App no longer holds it', () {
      expect(
        withSettings(
          facts(foregroundPackage: 'com.example.reader'),
          settings(gate: false),
          quiet: {'com.example.reader'},
        ),
        isNull,
      );
    });

    test('the defaults behave exactly as before', () {
      expect(
        withSettings(facts(game: true), const NudgeSettings.defaults()),
        SuppressionReason.game,
      );
    });
  });
}
