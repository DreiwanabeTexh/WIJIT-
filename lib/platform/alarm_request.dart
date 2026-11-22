/// What kind of hard reminder rings (constitution V: only these use the loud path; soft nudges
/// stay the quiet OJO bubble). Pure Dart.
enum AlarmKind { alarm, medication }

/// One alarm to ring at an absolute time, even with the app closed (spec 012).
class AlarmRequest {
  const AlarmRequest({
    required this.id,
    required this.at,
    required this.title,
    required this.message,
    required this.kind,
  });

  factory AlarmRequest.fromMap(Map<Object?, Object?> map) {
    final kindName = map['kind'];
    return AlarmRequest(
      id: (map['id'] as num).toInt(),
      at: DateTime.fromMillisecondsSinceEpoch((map['atMillis'] as num).toInt(), isUtc: true),
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      kind: AlarmKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => AlarmKind.alarm,
      ),
    );
  }

  /// Scheduling the same id again replaces the earlier alarm.
  final int id;
  final DateTime at;
  final String title;
  final String message;
  final AlarmKind kind;

  Map<String, Object?> toMap() => {
        'id': id,
        'atMillis': at.millisecondsSinceEpoch,
        'title': title,
        'message': message,
        'kind': kind.name,
      };

  @override
  bool operator ==(Object other) =>
      other is AlarmRequest &&
      other.id == id &&
      other.at.millisecondsSinceEpoch == at.millisecondsSinceEpoch &&
      other.title == title &&
      other.message == message &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(id, at.millisecondsSinceEpoch, title, message, kind);

  @override
  String toString() => 'AlarmRequest(id: $id, at: $at, title: $title, kind: $kind)';
}
