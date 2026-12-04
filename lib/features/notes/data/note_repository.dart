import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/local_writer.dart';

/// Reads and changes notes. Reads come only from the local database;
/// changes go through [LocalWriter], so they sync.
class NoteRepository {
  NoteRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  Future<NoteRecord?> find(String id) =>
      (_db.select(_db.notes)..where((n) => n.id.equals(id) & n.deleted.equals(false)))
          .getSingleOrNull();

  /// Notes that aren't archived: pinned first, then newest.
  Stream<List<NoteRecord>> watchAll() =>
      (_db.select(_db.notes)
            ..where((n) => n.deleted.equals(false) & n.archived.equals(false))
            ..orderBy([
              (n) => OrderingTerm.desc(n.pinned),
              (n) => OrderingTerm.desc(n.clientUpdated),
              (n) => OrderingTerm.asc(n.id),
            ]))
          .watch();

  /// Adds a note and returns its id. Only the title is required.
  Future<String> add(NotesCompanion note) {
    final title = note.title;
    if (!title.present || title.value.trim().isEmpty) {
      throw ArgumentError('A note needs a title.');
    }
    return _writer.insert(_db.notes, note.copyWith(title: Value(title.value.trim())));
  }

  Future<void> edit(String id, NotesCompanion changes) => _writer.update(_db.notes, id, changes);

  Future<void> delete(String id) => _writer.delete(_db.notes, id);
}
