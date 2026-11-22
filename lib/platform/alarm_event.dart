/// What happened to an alarm. Pure Dart.
enum AlarmEventType { rang, stopped, snoozed }

class AlarmEvent {
  const AlarmEvent(this.id, this.type);

  /// Reads a native event map; returns null for anything unknown so a newer native side
  /// cannot crash an older app.
  static AlarmEvent? tryParse(Map<Object?, Object?> map) {
    final id = map['id'];
    if (id is! num) return null;
    for (final t in AlarmEventType.values) {
      if (t.name == map['type']) return AlarmEvent(id.toInt(), t);
    }
    return null;
  }

  final int id;
  final AlarmEventType type;

  @override
  bool operator ==(Object other) =>
      other is AlarmEvent && other.id == id && other.type == type;

  @override
  int get hashCode => Object.hash(id, type);

  @override
  String toString() => 'AlarmEvent($id, ${type.name})';
}
