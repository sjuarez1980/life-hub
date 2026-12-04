import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';

/// Reads and changes lists and their items. Reads come only from the local
/// database; changes go through [LocalWriter], so they sync.
class ListRepository {
  ListRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// The name of the list quick-add uses when no list is chosen.
  static const quickListName = 'To-do';

  /// The id of [owner]'s quick-add list. It is made the first time an item
  /// is added with no list chosen; the id is worked out from the owner, so
  /// two devices make the same list.
  static String quickListId(String owner) => derivedId('quick-add-list:$owner');

  Future<ListRecord?> findList(String id) =>
      (_db.select(_db.plannerLists)..where((l) => l.id.equals(id) & l.deleted.equals(false)))
          .getSingleOrNull();

  /// Lists that aren't archived, in their order, then by name.
  Stream<List<ListRecord>> watchLists() =>
      (_db.select(_db.plannerLists)
            ..where((l) => l.deleted.equals(false) & l.archived.equals(false))
            ..orderBy([
              (l) => OrderingTerm.asc(l.sortOrder),
              (l) => OrderingTerm.asc(l.name),
              (l) => OrderingTerm.asc(l.id),
            ]))
          .watch();

  /// The items on list [listId], in their order.
  Stream<List<ListItemRecord>> watchItems(String listId) =>
      (_db.select(_db.listItems)
            ..where((i) => i.listId.equals(listId) & i.deleted.equals(false))
            ..orderBy([(i) => OrderingTerm.asc(i.sortOrder), (i) => OrderingTerm.asc(i.id)]))
          .watch();

  /// Adds a list and returns its id. Needs a name.
  Future<String> addList(String name, {ListType type = ListType.todo}) {
    if (name.trim().isEmpty) throw ArgumentError('A list needs a name.');
    return _writer.insert(
      _db.plannerLists,
      PlannerListsCompanion(name: Value(name.trim()), listType: Value(type)),
    );
  }

  /// Adds an item to [listId] or, with none, to the quick-add list (made
  /// now if needed). Returns the item's id. The item goes to the end.
  Future<String> addItem(String name, {String? listId, String? quantity, String? notes}) =>
      _writer.transaction(() async {
        if (name.trim().isEmpty) throw ArgumentError('A list item needs a name.');
        final list = listId ?? await _quickList();
        final last =
            await (_db.select(_db.listItems)
                  ..where((i) => i.listId.equals(list) & i.deleted.equals(false))
                  ..orderBy([(i) => OrderingTerm.desc(i.sortOrder)])
                  ..limit(1))
                .getSingleOrNull();
        return _writer.insert(
          _db.listItems,
          ListItemsCompanion(
            listId: Value(list),
            name: Value(name.trim()),
            quantity: Value(_blankToNull(quantity)),
            notes: Value(_blankToNull(notes)),
            sortOrder: Value((last?.sortOrder ?? 0) + 1),
          ),
        );
      });

  Future<void> setChecked(String itemId, bool checked) =>
      _writer.update(_db.listItems, itemId, ListItemsCompanion(checked: Value(checked)));

  Future<void> deleteItem(String itemId) => _writer.delete(_db.listItems, itemId);

  Future<String> _quickList() async {
    final id = quickListId(_writer.ownerId);
    // Any row, deleted or not: a deleted quick list comes back.
    final existing = await (_db.select(
      _db.plannerLists,
    )..where((l) => l.id.equals(id))).getSingleOrNull();
    if (existing == null || existing.deleted) {
      await _writer.put(
        _db.plannerLists,
        id,
        const PlannerListsCompanion(name: Value(quickListName), listType: Value(ListType.todo)),
        clientUpdated: generatedRecordTime,
      );
    }
    return id;
  }

  static String? _blankToNull(String? text) =>
      text == null || text.trim().isEmpty ? null : text.trim();
}

/// Keeps the quick-add list's id in step with its owner when a device-only
/// planner moves to an account; its items follow it.
class QuickListSetup implements PlannerSetup {
  const QuickListSetup();

  @override
  Future<void> plannerReady(PlannerReady ready) async {}

  @override
  Future<void> ownerChanged(AppDatabase db, {required String from, required String to}) async {
    final oldId = ListRepository.quickListId(from);
    final newId = ListRepository.quickListId(to);
    await db.customUpdate(
      'UPDATE lists SET id = ? WHERE id = ?',
      variables: [Variable<String>(newId), Variable<String>(oldId)],
      updates: {db.plannerLists},
      updateKind: UpdateKind.update,
    );
    await db.customUpdate(
      'UPDATE list_items SET list_id = ? WHERE list_id = ?',
      variables: [Variable<String>(newId), Variable<String>(oldId)],
      updates: {db.listItems},
      updateKind: UpdateKind.update,
    );
  }
}
