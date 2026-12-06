import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';
import 'package:life_hub/features/lists/domain/list_logic.dart';

/// Which lists the Lists page shows.
enum ListShelf {
  lists('Lists'),
  templates('Templates'),
  archived('Archived');

  const ListShelf(this.label);

  final String label;
}

/// A list with how many items it has, for the Lists home.
class ListSummary {
  const ListSummary(this.list, {required this.itemCount, required this.checkedCount});

  final ListRecord list;
  final int itemCount;
  final int checkedCount;

  int get openCount => itemCount - checkedCount;
}

/// Reads and changes lists and their items. Reads come only from the local
/// database; changes go through [LocalWriter], so they sync.
class ListRepository {
  ListRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// The name of the list quick-add uses when no list is chosen.
  static const quickListName = 'To-do';

  /// The name the active grocery list starts with.
  static const groceryListName = 'Groceries';

  /// The id of [owner]'s quick-add list. It is made the first time an item
  /// is added with no list chosen; the id is worked out from the owner, so
  /// two devices make the same list.
  static String quickListId(String owner) => derivedId('quick-add-list:$owner');

  /// The id of [owner]'s active grocery list, worked out from the owner so
  /// every device makes the same one (see [activeGroceryList]).
  static String activeGroceryId(String owner) => derivedId('active-grocery:$owner');

  /// The id of [owner]'s Family Hub list of [type] (gift ideas, outing
  /// ideas), worked out from the owner so every device makes the same one
  /// (see [familyList]).
  static String familyListId(String owner, ListType type) =>
      derivedId('family-list:${type.wire}:$owner');

  /// The lists the Family Hub opens from its tools, with their names.
  static const familyLists = {
    ListType.giftIdeas: 'Gift ideas',
    ListType.outingIdeas: 'Family outing ideas',
  };

  /// "Packing (copy)".
  static String copyName(String name) => '$name (copy)';

  Future<ListRecord?> findList(String id) => (_db.select(
    _db.plannerLists,
  )..where((l) => l.id.equals(id) & l.deleted.equals(false))).getSingleOrNull();

  Stream<ListRecord?> watchList(String id) => (_db.select(
    _db.plannerLists,
  )..where((l) => l.id.equals(id) & l.deleted.equals(false))).watchSingleOrNull();

  /// Everyday lists (not archived, not templates), in their order, then by
  /// name. Quick add picks from these.
  Stream<List<ListRecord>> watchLists() =>
      (_db.select(_db.plannerLists)
            ..where(
              (l) =>
                  l.deleted.equals(false) & l.archived.equals(false) & l.isTemplate.equals(false),
            )
            ..orderBy([
              (l) => OrderingTerm.asc(l.sortOrder),
              (l) => OrderingTerm.asc(l.name),
              (l) => OrderingTerm.asc(l.id),
            ]))
          .watch();

  /// The lists on [shelf] with their item counts: the active grocery list
  /// first, then by name.
  Stream<List<ListSummary>> watchSummaries(ListShelf shelf) {
    final where = switch (shelf) {
      ListShelf.lists => 'l.archived = 0 AND l.is_template = 0',
      ListShelf.templates => 'l.is_template = 1',
      ListShelf.archived => 'l.archived = 1 AND l.is_template = 0',
    };
    return _db
        .customSelect(
          'SELECT l.*, '
          '(SELECT COUNT(*) FROM list_items i WHERE i.list_id = l.id AND i.deleted = 0) '
          'AS item_count, '
          '(SELECT COUNT(*) FROM list_items i WHERE i.list_id = l.id AND i.deleted = 0 '
          'AND i.checked = 1) AS checked_count '
          'FROM lists l WHERE l.deleted = 0 AND $where '
          'ORDER BY l.is_active_grocery DESC, l.name COLLATE NOCASE, l.id',
          readsFrom: {_db.plannerLists, _db.listItems},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              ListSummary(
                _db.plannerLists.map(row.data),
                itemCount: row.read<int>('item_count'),
                checkedCount: row.read<int>('checked_count'),
              ),
          ],
        );
  }

  /// The items on list [listId], in their order.
  Stream<List<ListItemRecord>> watchItems(String listId) =>
      (_db.select(_db.listItems)
            ..where((i) => i.listId.equals(listId) & i.deleted.equals(false))
            ..orderBy([(i) => OrderingTerm.asc(i.sortOrder), (i) => OrderingTerm.asc(i.id)]))
          .watch();

  /// Every unchecked item on any list.
  Stream<List<ListItemRecord>> watchOpenItems() => (_db.select(
    _db.listItems,
  )..where((i) => i.deleted.equals(false) & i.checked.equals(false))).watch();

  Future<List<ListItemRecord>> _items(String listId) =>
      (_db.select(_db.listItems)
            ..where((i) => i.listId.equals(listId) & i.deleted.equals(false))
            ..orderBy([(i) => OrderingTerm.asc(i.sortOrder), (i) => OrderingTerm.asc(i.id)]))
          .get();

  Future<ListItemRecord> _item(String id) async {
    final item = await (_db.select(
      _db.listItems,
    )..where((i) => i.id.equals(id) & i.deleted.equals(false))).getSingleOrNull();
    if (item == null) throw StateError('No list item $id.');
    return item;
  }

  Future<ListRecord> _list(String id) async {
    final list = await findList(id);
    if (list == null) throw StateError('No list $id.');
    return list;
  }

  // Lists

  /// Adds a list and returns its id. Needs a name.
  Future<String> addList(String name, {ListType type = ListType.todo, bool template = false}) {
    if (name.trim().isEmpty) throw ArgumentError('A list needs a name.');
    return _writer.insert(
      _db.plannerLists,
      PlannerListsCompanion(
        name: Value(name.trim()),
        listType: Value(type),
        isTemplate: Value(template),
      ),
    );
  }

  Future<void> renameList(String id, String name) async {
    if (name.trim().isEmpty) throw ArgumentError('A list needs a name.');
    final list = await _list(id);
    if (list.name == name.trim()) return;
    await _writer.update(_db.plannerLists, id, PlannerListsCompanion(name: Value(name.trim())));
  }

  /// Changes what a list is for. The active grocery list stays a grocery
  /// list.
  Future<void> setListType(String id, ListType type) async {
    final list = await _list(id);
    if (list.isActiveGrocery && type != ListType.grocery) {
      throw StateError('The grocery list stays a grocery list.');
    }
    if (list.listType == type) return;
    await _writer.update(_db.plannerLists, id, PlannerListsCompanion(listType: Value(type)));
  }

  /// Archives a finished list, or brings it back. The active grocery list
  /// can't be archived: the dashboard and Recipes add to it.
  Future<void> setArchived(String id, bool archived) async {
    final list = await _list(id);
    if (archived && list.isActiveGrocery) {
      throw StateError("The grocery list can't be archived.");
    }
    if (list.archived == archived) return;
    await _writer.update(_db.plannerLists, id, PlannerListsCompanion(archived: Value(archived)));
  }

  /// Deletes a list and its items. The active grocery list can't be
  /// deleted.
  Future<void> deleteList(String id) => _writer.transaction(() async {
    final list = await _list(id);
    if (list.isActiveGrocery) throw StateError("The grocery list can't be deleted.");
    for (final item in await _items(id)) {
      await _writer.delete(_db.listItems, item.id);
    }
    await _writer.delete(_db.plannerLists, id);
  });

  /// Copies list [id] and its items (all unchecked) to a new list and
  /// returns its id. [asTemplate] says whether the copy is a template
  /// (null: the same as the original). The copy is never the active
  /// grocery list. Its name is [name], or "Name (copy)" for a plain
  /// duplicate and the same name for a template or a list started from
  /// one.
  Future<String> duplicate(String id, {String? name, bool? asTemplate}) =>
      _writer.transaction(() async {
        final source = await _list(id);
        final template = asTemplate ?? source.isTemplate;
        final sameShelf = template == source.isTemplate;
        final newName = name?.trim().isNotEmpty == true
            ? name!.trim()
            : sameShelf
            ? copyName(source.name)
            : source.name;
        final copy = await _writer.insert(
          _db.plannerLists,
          PlannerListsCompanion(
            name: Value(newName),
            listType: Value(source.listType),
            isTemplate: Value(template),
          ),
        );
        for (final item in await _items(id)) {
          await _writer.insert(
            _db.listItems,
            ListItemsCompanion(
              listId: Value(copy),
              name: Value(item.name),
              quantity: Value(item.quantity),
              unit: Value(item.unit),
              category: Value(item.category),
              priority: Value(item.priority),
              dueDate: Value(item.dueDate),
              assignedPersonId: Value(item.assignedPersonId),
              notes: Value(item.notes),
              sourceType: Value(item.sourceType),
              sourceId: Value(item.sourceId),
              sortOrder: Value(item.sortOrder),
            ),
          );
        }
        return copy;
      });

  /// Keeps a copy of list [id] as a template and returns the template's id.
  Future<String> saveAsTemplate(String id, {String? name}) =>
      duplicate(id, name: name, asTemplate: true);

  /// Starts a new everyday list from template [templateId] and returns its
  /// id. The template stays as it was.
  Future<String> startFromTemplate(String templateId, {String? name}) =>
      duplicate(templateId, name: name, asTemplate: false);

  /// The account's one active grocery list (the dashboard and Recipes add
  /// to it), made now if there isn't one yet. Its id is worked out from the
  /// owner, so two devices that make it at the same time make the same
  /// record, and the server keeps it to one per account.
  Future<String> activeGroceryList() async {
    final id = activeGroceryId(_writer.ownerId);
    // Any row, deleted or not: a deleted one comes back.
    final existing = await (_db.select(
      _db.plannerLists,
    )..where((l) => l.id.equals(id))).getSingleOrNull();
    if (existing == null || existing.deleted) {
      await _writer.put(
        _db.plannerLists,
        id,
        const PlannerListsCompanion(
          name: Value(groceryListName),
          listType: Value(ListType.grocery),
          isActiveGrocery: Value(true),
        ),
        clientUpdated: generatedRecordTime,
      );
    }
    return id;
  }

  /// The list the Family Hub opens for [type] (one of [familyLists]): the
  /// first everyday list of that type, or, when there is none, the
  /// Family Hub's own one, made now (or brought back if it was deleted).
  Future<String> familyList(ListType type) async {
    final name = familyLists[type];
    if (name == null) throw ArgumentError('No Family Hub list for ${type.label}.');
    final first =
        await (_db.select(_db.plannerLists)
              ..where(
                (l) =>
                    l.deleted.equals(false) &
                    l.archived.equals(false) &
                    l.isTemplate.equals(false) &
                    l.listType.equals(type.wire),
              )
              ..orderBy([
                (l) => OrderingTerm.asc(l.sortOrder),
                (l) => OrderingTerm.asc(l.name),
                (l) => OrderingTerm.asc(l.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (first != null) return first.id;
    final id = familyListId(_writer.ownerId, type);
    final own = await findList(id);
    if (own != null) {
      // Archived (or a template, or its type changed): bring it back as is.
      await _writer.update(
        _db.plannerLists,
        id,
        PlannerListsCompanion(
          archived: const Value(false),
          isTemplate: const Value(false),
          listType: Value(type),
        ),
      );
      return id;
    }
    await _writer.put(
      _db.plannerLists,
      id,
      PlannerListsCompanion(name: Value(name), listType: Value(type), archived: const Value(false)),
      clientUpdated: generatedRecordTime,
    );
    return id;
  }

  // Items

  /// Adds an item to [listId] or, with none, to the quick-add list (made
  /// now if needed). Returns the item's id. The item goes to the end.
  Future<String> addItem(
    String name, {
    String? listId,
    String? quantity,
    String? unit,
    String? category,
    String? notes,
    TaskPriority priority = TaskPriority.none,
    LocalDate? dueDate,
    ListItemSource? sourceType,
    String? sourceId,
  }) => _writer.transaction(() async {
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
        unit: Value(_blankToNull(unit)),
        category: Value(_blankToNull(category)),
        notes: Value(_blankToNull(notes)),
        priority: Value(priority),
        dueDate: Value(dueDate),
        sourceType: Value(sourceId == null ? null : sourceType),
        sourceId: Value(sourceType == null ? null : sourceId),
        sortOrder: Value(sortOrderBetween(last?.sortOrder, null)!),
      ),
    );
  });

  /// Fast add: "2 lb chicken" adds chicken, 2 lb. On a grocery list the
  /// item goes in its aisle when the name gives it away.
  Future<String> quickAdd(String listId, String text) async {
    final parsed = QuickItem.parse(text);
    final list = await _list(listId);
    return addItem(
      parsed.name,
      listId: listId,
      quantity: parsed.quantity,
      unit: parsed.unit,
      category: list.listType == ListType.grocery ? GroceryAisles.guess(parsed.name) : null,
    );
  }

  /// Saves the item's fields from the item editor.
  Future<void> updateItem(
    String id, {
    required String name,
    String? quantity,
    String? unit,
    String? category,
    String? notes,
    TaskPriority priority = TaskPriority.none,
    LocalDate? dueDate,
  }) {
    if (name.trim().isEmpty) throw ArgumentError('A list item needs a name.');
    return _writer.update(
      _db.listItems,
      id,
      ListItemsCompanion(
        name: Value(name.trim()),
        quantity: Value(_blankToNull(quantity)),
        unit: Value(_blankToNull(unit)),
        category: Value(_blankToNull(category)),
        notes: Value(_blankToNull(notes)),
        priority: Value(priority),
        dueDate: Value(dueDate),
      ),
    );
  }

  Future<void> setChecked(String itemId, bool checked) =>
      _writer.update(_db.listItems, itemId, ListItemsCompanion(checked: Value(checked)));

  Future<void> deleteItem(String itemId) => _writer.delete(_db.listItems, itemId);

  /// Moves an item to sit between [afterId] and [beforeId] (either may be
  /// null: the start or the end). Only the moved item changes, so a move
  /// on one device and a check-off on another don't overwrite each other.
  /// When there is no room left between the two, the list is numbered
  /// again first.
  Future<void> moveItem(String itemId, {String? afterId, String? beforeId}) =>
      _writer.transaction(() async {
        final item = await _item(itemId);
        Future<double?> orderOf(String? id) async =>
            id == null ? null : (await _item(id)).sortOrder;
        var order = sortOrderBetween(await orderOf(afterId), await orderOf(beforeId));
        if (order == null) {
          await _renumber(item.listId);
          order = sortOrderBetween(await orderOf(afterId), await orderOf(beforeId))!;
        }
        if (order == item.sortOrder) return;
        await _writer.update(_db.listItems, itemId, ListItemsCompanion(sortOrder: Value(order)));
      });

  Future<void> _renumber(String listId) async {
    final items = await _items(listId);
    for (var i = 0; i < items.length; i++) {
      final order = (i + 1).toDouble();
      if (items[i].sortOrder != order) {
        await _writer.update(
          _db.listItems,
          items[i].id,
          ListItemsCompanion(sortOrder: Value(order)),
        );
      }
    }
  }

  /// Deletes the checked items on [listId]; returns how many.
  Future<int> clearChecked(String listId) => _writer.transaction(() async {
    final checked = [
      for (final i in await _items(listId))
        if (i.checked) i,
    ];
    for (final item in checked) {
      await _writer.delete(_db.listItems, item.id);
    }
    return checked.length;
  });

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

/// Keeps the ids of the lists made by rule (the quick-add list and the
/// active grocery list) in step with their owner when a device-only
/// planner moves to an account; their items follow them.
class QuickListSetup implements PlannerSetup {
  const QuickListSetup();

  @override
  Future<void> plannerReady(PlannerReady ready) async {}

  @override
  Future<void> ownerChanged(AppDatabase db, {required String from, required String to}) async {
    for (final idOf in <String Function(String)>[
      ListRepository.quickListId,
      ListRepository.activeGroceryId,
      for (final type in ListRepository.familyLists.keys)
        (owner) => ListRepository.familyListId(owner, type),
    ]) {
      final oldId = idOf(from);
      final newId = idOf(to);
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
}
