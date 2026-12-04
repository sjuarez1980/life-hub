import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/local_writer.dart';

/// Reads and changes task categories (local database plus [LocalWriter]).
class CategoryRepository {
  CategoryRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// Categories that aren't deleted, in their sort order.
  Stream<List<CategoryRecord>> watchAll() =>
      (_db.select(_db.categories)
            ..where((c) => c.deleted.equals(false))
            ..orderBy([
              (c) => OrderingTerm.asc(c.sort),
              (c) => OrderingTerm.asc(c.name),
              (c) => OrderingTerm.asc(c.id),
            ]))
          .watch();

  Future<CategoryRecord?> find(String id) =>
      (_db.select(_db.categories)
            ..where((c) => c.id.equals(id) & c.deleted.equals(false)))
          .getSingleOrNull();

  Future<String> add(CategoriesCompanion category) =>
      _writer.insert(_db.categories, category);

  Future<void> edit(String id, CategoriesCompanion changes) =>
      _writer.update(_db.categories, id, changes);

  /// Deletes a category. Tasks keep its id and show no category.
  Future<void> delete(String id) => _writer.delete(_db.categories, id);
}

/// Reads and changes tags (local database plus [LocalWriter]).
class TagRepository {
  TagRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  Stream<List<TagRecord>> watchAll() =>
      (_db.select(_db.taskTags)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.name), (t) => OrderingTerm.asc(t.id)]))
          .watch();

  Future<String> add(String name, {String? color}) =>
      _writer.insert(
        _db.taskTags,
        TaskTagsCompanion(name: Value(name.trim()), color: Value(color)),
      );

  Future<void> edit(String id, TaskTagsCompanion changes) =>
      _writer.update(_db.taskTags, id, changes);

  /// Deletes a tag. Tasks keep its id in their list and show it no more.
  Future<void> delete(String id) => _writer.delete(_db.taskTags, id);
}
