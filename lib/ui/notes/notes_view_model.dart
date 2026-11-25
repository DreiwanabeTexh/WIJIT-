import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_note_repository.dart';
import '../../data/features/notes_feature.dart';
import '../../data/models/note.dart';
import '../../data/repositories/note_repository.dart';
import '../../domain/clock.dart';

/// Screen contract for Notes (Spec 008).
abstract class NotesViewModel extends ChangeNotifier {
  List<Note> get notes;
  String get searchQuery;
  List<Note> get filteredNotes;
  bool get isLoading;
  String? get errorMessage;

  void setSearchQuery(String query);
  Future<void> refresh();
  Future<Note> addNote({
    required String title,
    required String content,
    bool isPinned = false,
  });
  Future<void> editNote(Note note);
  Future<void> togglePin(int noteId);
  Future<void> deleteNote(int noteId);
  void clearError();
}

/// Real repository-backed [NotesViewModel] delegating to [NotesFeature].
class RepositoryNotesViewModel extends NotesViewModel {
  RepositoryNotesViewModel(
    NoteRepository repo, {
    Clock? clock,
    List<Note> initialNotes = const [],
  }) : _feature = NotesFeature(repo, clock ?? const SystemClock()),
       _notes = List<Note>.unmodifiable(initialNotes);

  final NotesFeature _feature;
  List<Note> _notes;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  List<Note> get notes => _notes;

  @override
  String get searchQuery => _searchQuery;

  @override
  List<Note> get filteredNotes {
    final trimmed = _searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return _notes;
    return List<Note>.unmodifiable(
      _notes.where(
        (n) =>
            n.title.toLowerCase().contains(trimmed) ||
            n.content.toLowerCase().contains(trimmed),
      ),
    );
  }

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _notes = await _feature.listAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  Future<Note> addNote({
    required String title,
    required String content,
    bool isPinned = false,
  }) async {
    _errorMessage = null;
    try {
      final created = await _feature.create(
        title: title,
        content: content,
        isPinned: isPinned,
      );
      _notes = await _feature.listAll();
      notifyListeners();
      return created;
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Invalid note';
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> editNote(Note note) async {
    _errorMessage = null;
    await _feature.edit(
      note.id,
      title: note.title,
      content: note.content,
      isPinned: note.isPinned,
    );
    _notes = await _feature.listAll();
    notifyListeners();
  }

  @override
  Future<void> togglePin(int noteId) async {
    _errorMessage = null;
    try {
      await _feature.togglePin(noteId);
    } on StateError {
      return;
    }
    _notes = await _feature.listAll();
    notifyListeners();
  }

  @override
  Future<void> deleteNote(int noteId) async {
    _errorMessage = null;
    await _feature.delete(noteId);
    _notes = await _feature.listAll();
    notifyListeners();
  }
}

/// Checkpoint 1 fake implementation for Assets 1's Notes screen.
class FakeNotesViewModel extends RepositoryNotesViewModel {
  factory FakeNotesViewModel({
    Clock? clock,
    bool seeded = true,
    List<Note>? initialNotes,
  }) {
    final activeClock = clock ?? const SystemClock();
    final seed =
        initialNotes ?? (seeded ? _defaultNotes(activeClock.now()) : const []);
    return FakeNotesViewModel._(
      InMemoryNoteRepository(initialNotes: seed),
      clock: activeClock,
      initialNotes: _sort(seed),
    );
  }

  FakeNotesViewModel._(super.repo, {super.clock, super.initialNotes});

  static List<Note> _sort(Iterable<Note> items) {
    final list = items.toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        final cmp = b.updatedAt.compareTo(a.updatedAt);
        return cmp != 0 ? cmp : b.id.compareTo(a.id);
      });
    return list;
  }

  static List<Note> _defaultNotes(DateTime now) => [
    Note(
      id: 1,
      title: 'Campus checklist',
      content: 'Bring water bottle, charger, and lab notebook.',
      isPinned: true,
      createdAt: now.subtract(const Duration(hours: 2)),
      updatedAt: now.subtract(const Duration(hours: 1)),
    ),
    Note(
      id: 2,
      title: 'Study goals',
      content: 'Review lecture slides and finish practice quiz.',
      isPinned: false,
      createdAt: now.subtract(const Duration(hours: 3)),
      updatedAt: now.subtract(const Duration(minutes: 30)),
    ),
  ];
}
