import '../models/note.dart';

/// Local storage contract for `notes`. Pure Dart (constitution II).
abstract class NoteRepository {
  /// All notes ordered pinned first, then `updatedAt` descending, then ID desc.
  Future<List<Note>> getAll();

  Future<Note?> getById(int id);
  Future<Note> create(NoteDraft draft);
  Future<void> update(Note note);
  Future<void> delete(int id);
}
