import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// What a list is for. [wire] is the stored value.
enum ListType {
  grocery('grocery', 'Grocery'),
  todo('todo', 'To-do'),
  packing('packing', 'Packing'),
  shopping('shopping', 'Shopping'),
  giftIdeas('gift_ideas', 'Gift ideas'),
  schoolSupplies('school_supplies', 'School supplies'),
  homeProjects('home_projects', 'Home projects'),
  travel('travel', 'Travel'),
  errands('errands', 'Errands'),
  outingIdeas('outing_ideas', 'Outing ideas'),
  custom('custom', 'Custom');

  const ListType(this.wire, this.label);

  final String wire;
  final String label;
}

String _listTypeWire(ListType t) => t.wire;

const listTypeConverter = WireEnumConverter<ListType>(ListType.values, _listTypeWire);

/// Checklists (the server's `lists` collection).
@DataClassName('ListRecord')
class PlannerLists extends Table with OwnedRecord {
  @override
  String get tableName => 'lists';

  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get listType =>
      text().map(listTypeConverter).withDefault(Constant(ListType.todo.wire))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  RealColumn get sortOrder => real().withDefault(const Constant(0))();

  /// Kept to start new lists from; not shown with the everyday lists.
  BoolColumn get isTemplate => boolean().withDefault(const Constant(false))();

  /// The account's one grocery list, the one the dashboard and Recipes add
  /// to (see `ListRepository.activeGroceryList`).
  BoolColumn get isActiveGrocery => boolean().withDefault(const Constant(false))();
}

/// Where a list item came from, when something else added it.
enum ListItemSource {
  recipe('recipe'),
  project('project');

  const ListItemSource(this.wire);

  final String wire;
}

String _sourceWire(ListItemSource s) => s.wire;

const listItemSourceConverter = WireEnumConverter<ListItemSource>(
  ListItemSource.values,
  _sourceWire,
);

/// Items on a list (the server's `list_items` collection). [listId] is the
/// list's id.
@DataClassName('ListItemRecord')
class ListItems extends Table with OwnedRecord {
  TextColumn get listId => text()();
  TextColumn get name => text().withLength(min: 1, max: 500)();
  TextColumn get quantity => text().nullable()();
  BoolColumn get checked => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  RealColumn get sortOrder => real().withDefault(const Constant(0))();

  /// "lb", "cans".
  TextColumn get unit => text().nullable()();

  /// A grocery aisle ("Produce") or any group name. Null: not grouped.
  TextColumn get category => text().nullable()();
  TextColumn get priority =>
      text().map(priorityConverter).withDefault(Constant(TaskPriority.none.wire))();
  TextColumn get dueDate => text().map(const LocalDateConverter()).nullable()();

  /// A person's id, for when People exist.
  TextColumn get assignedPersonId => text().nullable()();

  /// What added the item (a recipe or a project) and its id; null when it
  /// was typed in.
  TextColumn get sourceType => text().map(listItemSourceConverter).nullable()();
  TextColumn get sourceId => text().nullable()();
}
