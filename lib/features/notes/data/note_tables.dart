import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// Free-form notes (the server's `notes` collection).
@DataClassName('NoteRecord')
class Notes extends Table with OwnedRecord {
  TextColumn get title => text().withLength(min: 1, max: 500)();
  TextColumn get content => text().nullable()();

  /// A category id.
  TextColumn get category => text().nullable()();

  /// Tag ids, as a JSON array.
  TextColumn get tags =>
      text().map(const IdListConverter()).withDefault(const Constant('[]'))();

  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}
