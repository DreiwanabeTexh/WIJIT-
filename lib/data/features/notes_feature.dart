import '../../domain/clock.dart';
import '../models/note.dart';
import '../repositories/note_repository.dart';

/// Pure-Dart feature logic for Notes (Spec 008).
class NotesFeature {
  NotesFeature(this._repo, this._clock);

  final NoteRepository _repo;
  final Clock _clock;

  Future<List<Note>> listAll() => _repo.getAll();

  /// Case-insensitive substring search over title and content, preserving
  /// pinned-first ordering.
  Future<List<Note>> search(String query) async {
    final all = await _repo.getAll();
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return all;
    return List<Note>.unmodifiable(
      all.where(
        (n) =>
            n.title.toLowerCase().contains(trimmed) ||
            n.content.toLowerCase().contains(trimmed),
      ),
    );
  }

  Future<Note> create({
    required String title,
    String content = '',
    bool isPinned = false,
  }) => _repo.create(
    NoteDraft(
      title: title,
      content: content,
      isPinned: isPinned,
      createdAt: _clock.now(),
    ),
  );

  Future<Note> edit(
    int id, {
    String? title,
    String? content,
    bool? isPinned,
  }) async {
    final existing = await _repo.getById(id);
    if (existing == null) {
      throw StateError('Note $id does not exist');
    }
    final updated = existing.copyWith(
      title: title,
      content: content,
      isPinned: isPinned,
      updatedAt: _clock.now(),
    );
    await _repo.update(updated);
    return updated;
  }

  Future<Note> togglePin(int id) async {
    final existing = await _repo.getById(id);
    if (existing == null) {
      throw StateError('Note $id does not exist');
    }
    return edit(id, isPinned: !existing.isPinned);
  }

  Future<void> delete(int id) => _repo.delete(id);
}
