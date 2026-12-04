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
}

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
}
