import 'package:flutter_test/flutter_test.dart';
import 'package:wijit/platform/alarm_event.dart';
import 'package:wijit/platform/alarm_request.dart';

void main() {
  final at = DateTime.utc(2026, 11, 23, 8, 0);
  final req = AlarmRequest(
    id: 7,
    at: at,
    title: 'Vitamin C',
    message: 'After breakfast',
    kind: AlarmKind.medication,
  );

  test('toMap uses epoch milliseconds and the kind name', () {
    expect(req.toMap(), {
      'id': 7,
      'atMillis': at.millisecondsSinceEpoch,
      'title': 'Vitamin C',
      'message': 'After breakfast',
      'kind': 'medication',
    });
  });

  test('fromMap round-trips', () {
    expect(AlarmRequest.fromMap(req.toMap()), req);
  });

  test('fromMap falls back to the plain alarm kind for an unknown kind', () {
    final map = {...req.toMap(), 'kind': 'something_new'};
    expect(AlarmRequest.fromMap(map).kind, AlarmKind.alarm);
  });

  test('has value equality and a different id is a different alarm', () {
    final same = AlarmRequest.fromMap(req.toMap());
    expect(same, req);
    expect(same.hashCode, req.hashCode);
    expect(
      AlarmRequest(id: 8, at: at, title: 'Vitamin C', message: 'After breakfast', kind: AlarmKind.medication),
      isNot(req),
    );
  });

  test('alarm events parse by name and ignore unknown types', () {
    expect(AlarmEvent.tryParse({'id': 7, 'type': 'rang'}),
        const AlarmEvent(7, AlarmEventType.rang));
    expect(AlarmEvent.tryParse({'id': 7, 'type': 'stopped'})?.type,
        AlarmEventType.stopped);
    expect(AlarmEvent.tryParse({'id': 7, 'type': 'snoozed'})?.type,
        AlarmEventType.snoozed);
    expect(AlarmEvent.tryParse({'id': 7, 'type': 'nope'}), isNull);
    expect(AlarmEvent.tryParse({'type': 'rang'}), isNull);
  });
}
