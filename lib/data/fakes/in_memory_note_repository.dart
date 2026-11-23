import '../models/note.dart';
import '../repositories/note_repository.dart';

/// Pure-Dart in-memory fake for [NoteRepository].
class InMemoryNoteRepository implements NoteRepository {
  InMemoryNoteRepository({Iterable<Note> initialNotes = const []}) {
    for (final note in initialNotes) {
      _notes[note.id] = note;
      if (note.id >= _nextId) _nextId = note.id + 1;
    }
  }

  final Map<int, Note> _notes = {};
  int _nextId = 1;

  @override
  Future<List<Note>> getAll() async {
    final list = _notes.values.toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return a.isPinned ? -1 : 1;
        }
        final cmp = b.updatedAt.compareTo(a.updatedAt);
        return cmp != 0 ? cmp : b.id.compareTo(a.id);
      });
    return List.unmodifiable(list);
  }

  @override
  Future<Note?> getById(int id) async => _notes[id];

  @override
  Future<Note> create(NoteDraft draft) async {
    final note = Note(
      id: _nextId++,
      title: draft.title,
      content: draft.content,
      isPinned: draft.isPinned,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );
    _notes[note.id] = note;
    return note;
  }

  @override
  Future<void> update(Note note) async {
    if (!_notes.containsKey(note.id)) {
      throw StateError('Note ${note.id} does not exist');
    }
    _notes[note.id] = note;
  }

  @override
  Future<void> delete(int id) async {
    _notes.remove(id);
  }
}
