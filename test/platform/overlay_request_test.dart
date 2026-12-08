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
  });
}
