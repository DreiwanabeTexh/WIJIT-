import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/overlay_request.dart';

void main() {
  group('OverlayRequest', () {
    const req = OverlayRequest(
      pose: 'peek',
      text: 'Had some water lately?',
      actionLabel: 'In a bit',
      corner: OverlayCorner.bottomLeft,
    );

    test('has value equality', () {
      const same = OverlayRequest(
        pose: 'peek',
        text: 'Had some water lately?',
        actionLabel: 'In a bit',
        corner: OverlayCorner.bottomLeft,
      );
      expect(req, same);
      expect(req.hashCode, same.hashCode);
      expect(
        req,
        isNot(
          const OverlayRequest(
            pose: 'peek',
            text: 'Had some water lately?',
            actionLabel: 'In a bit',
            corner: OverlayCorner.bottomRight,
          ),
        ),
      );
    });

    test('toMap carries pose, text, actionLabel and the corner name', () {
      expect(req.toMap(), {
        'pose': 'peek',
        'text': 'Had some water lately?',
        'actionLabel': 'In a bit',
        'corner': 'bottomLeft',
      });
    });

    test('toMap adds retractSeconds only when the request carries one', () {
      const timed = OverlayRequest(
        pose: 'peek',
        text: 'Had some water lately?',
        actionLabel: 'In a bit',
        corner: OverlayCorner.bottomLeft,
        retractSeconds: 12,
      );
      expect(timed.toMap()['retractSeconds'], 12);
      expect(req.toMap().containsKey('retractSeconds'), isFalse);
      expect(timed, isNot(req));
      expect(timed.copyWith(retractSeconds: 8).retractSeconds, 8);
    });

    test('toMap adds the prop name only when OJO holds one', () {
      const holding = OverlayRequest(
        pose: 'talk',
        text: 'Water time.',
        actionLabel: 'On it!',
        corner: OverlayCorner.bottomLeft,
        prop: 'cup',
      );
      expect(holding.toMap()['prop'], 'cup');
      expect(req.toMap().containsKey('prop'), isFalse);
      expect(holding, isNot(req));
      expect(holding.copyWith(retractSeconds: 9).prop, 'cup');
    });
    test(
      'toMap adds the chat extras (emote, reveal) only when set (spec 014)',
      () {
        const joke = OverlayRequest(
          pose: 'peek',
          text: 'Why did the phone wear glasses?',
          actionLabel: 'Why?',
          corner: OverlayCorner.bottomLeft,
          emote: 'heart',
          reveal: 'It lost its contacts!',
          revealLabel: 'Haha',
          revealEmote: 'laugh',
        );
        final map = joke.toMap();
        expect(map['emote'], 'heart');
        expect(map['reveal'], 'It lost its contacts!');
        expect(map['revealLabel'], 'Haha');
        expect(map['revealEmote'], 'laugh');
        for (final key in ['emote', 'reveal', 'revealLabel', 'revealEmote']) {
          expect(req.toMap().containsKey(key), isFalse, reason: key);
        }
        expect(joke, isNot(req));
        expect(joke.copyWith(retractSeconds: 9), isNot(joke));
        expect(joke.copyWith(retractSeconds: 9).reveal, joke.reveal);
        expect(joke.copyWith(retractSeconds: 9).revealEmote, 'laugh');
      },
    );
    test(
      'toMap adds the stage only when set, and copyWith keeps it (spec 015)',
      () {
        const walk = OverlayRequest(
          pose: 'talk',
          text: 'Just passing by!',
          actionLabel: 'Hi!',
          corner: OverlayCorner.bottomLeft,
          stage: 'walk',
        );
        expect(walk.toMap()['stage'], 'walk');
        expect(req.toMap().containsKey('stage'), isFalse);
        expect(walk, isNot(req));
        expect(walk.copyWith(retractSeconds: 9).stage, 'walk');
        expect(req.copyWith(stage: 'edge').stage, 'edge');
      },
    );
  });
}
