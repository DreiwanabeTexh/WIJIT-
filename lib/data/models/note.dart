String _requireNonEmpty(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError.value(value, field, 'must not be empty');
  }
  return trimmed;
}

/// Input used to create a new [Note]. Pure Dart (constitution II).
class NoteDraft {
  NoteDraft({
    required String title,
    this.content = '',
    this.isPinned = false,
    required this.createdAt,
    DateTime? updatedAt,
  }) : title = _requireNonEmpty(title, 'title'),
       updatedAt = updatedAt ?? createdAt;

  final String title;
  final String content;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Persisted local note (maps to `notes`). Pure Dart (constitution II).
class Note {
  Note({
    required this.id,
    required String title,
    this.content = '',
    this.isPinned = false,
    required this.createdAt,
    required this.updatedAt,
  }) : title = _requireNonEmpty(title, 'title') {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'must be positive');
    }
  }

  final int id;
  final String title;
  final String content;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note copyWith({
    int? id,
    String? title,
    String? content,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Note &&
      other.id == id &&
      other.title == title &&
      other.content == content &&
      other.isPinned == isPinned &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      Object.hash(id, title, content, isPinned, createdAt, updatedAt);

  @override
  String toString() => 'Note(id: $id, title: $title, isPinned: $isPinned)';
}
