import 'package:flutter/foundation.dart';

import '../../data/fakes/in_memory_note_repository.dart';
import '../../data/models/note.dart';
import '../../data/repositories/note_repository.dart';
import '../../domain/clock.dart';

/// Screen contract for Notes (Spec 008).
abstract class NotesViewModel extends ChangeNotifier {
  List<Note> get notes;
  bool get isLoading;
  String? get errorMessage;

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

/// Real repository-backed [NotesViewModel] (Checkpoint 3).
class RepositoryNotesViewModel extends NotesViewModel {
  RepositoryNotesViewModel(
    this._repo, {
    Clock? clock,
    List<Note> initialNotes = const [],
  }) : _clock = clock ?? const SystemClock(),
       _notes = List<Note>.unmodifiable(initialNotes);

  final NoteRepository _repo;
  final Clock _clock;
  List<Note> _notes;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  List<Note> get notes => _notes;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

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
      _notes = await _repo.getAll();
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
      final created = await _repo.create(
        NoteDraft(
          title: title,
          content: content,
          isPinned: isPinned,
          createdAt: _clock.now(),
        ),
      );
      _notes = await _repo.getAll();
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
    await _repo.update(note);
    _notes = await _repo.getAll();
    notifyListeners();
  }

  @override
  Future<void> togglePin(int noteId) async {
    _errorMessage = null;
    final existing = await _repo.getById(noteId);
    if (existing == null) return;
    await _repo.update(
      existing.copyWith(isPinned: !existing.isPinned, updatedAt: _clock.now()),
    );
    _notes = await _repo.getAll();
    notifyListeners();
  }

  @override
  Future<void> deleteNote(int noteId) async {
    _errorMessage = null;
    await _repo.delete(noteId);
    _notes = await _repo.getAll();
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
