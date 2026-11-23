import 'package:drift/drift.dart';

import '../models/note.dart';
import '../repositories/note_repository.dart';
import 'db_codecs.dart';
import 'wijit_database.dart';

/// Drift/SQLite implementation of [NoteRepository].
class DriftNoteRepository implements NoteRepository {
  DriftNoteRepository(this._db);

  final WijitDatabase _db;

  Note _mapRow(NoteRow row) => Note(
    id: row.id,
    title: row.title,
    content: row.content,
    isPinned: row.isPinned,
    createdAt: decodeDateTime(row.createdAtMicros),
    updatedAt: decodeDateTime(row.updatedAtMicros),
  );

  @override
  Future<List<Note>> getAll() async {
    final rows =
        await (_db.select(_db.notes)..orderBy([
              (t) => OrderingTerm.desc(t.isPinned),
              (t) => OrderingTerm.desc(t.updatedAtMicros),
              (t) => OrderingTerm.desc(t.id),
            ]))
            .get();
    return List.unmodifiable(rows.map(_mapRow));
  }

  @override
  Future<Note?> getById(int id) async {
    final row = await (_db.select(
      _db.notes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<Note> create(NoteDraft draft) async {
    final id = await _db
        .into(_db.notes)
        .insert(
          NotesCompanion.insert(
            title: draft.title,
            content: Value(draft.content),
            isPinned: Value(draft.isPinned),
            createdAtMicros: encodeDateTime(draft.createdAt),
            updatedAtMicros: encodeDateTime(draft.updatedAt),
          ),
        );
    return Note(
      id: id,
      title: draft.title,
      content: draft.content,
      isPinned: draft.isPinned,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );
  }

  @override
  Future<void> update(Note note) async {
    final updated =
        await (_db.update(_db.notes)..where((t) => t.id.equals(note.id))).write(
          NotesCompanion(
            title: Value(note.title),
            content: Value(note.content),
            isPinned: Value(note.isPinned),
            createdAtMicros: Value(encodeDateTime(note.createdAt)),
            updatedAtMicros: Value(encodeDateTime(note.updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('Note ${note.id} does not exist');
    }
  }

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_db.notes)..where((t) => t.id.equals(id))).go();
  }
}
