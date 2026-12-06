import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// How often a routine comes round. [wire] is the stored value.
enum RoutineFrequency {
  daily('daily', 'Daily'),
  weekly('weekly', 'Weekly'),
  monthly('monthly', 'Monthly'),
  seasonal('seasonal', 'Seasonal');

  const RoutineFrequency(this.wire, this.label);

  final String wire;
  final String label;
}

String _frequencyWire(RoutineFrequency f) => f.wire;

const routineFrequencyConverter = WireEnumConverter<RoutineFrequency>(
  RoutineFrequency.values,
  _frequencyWire,
);

/// Household routines (the server's `routines` collection): chores on a
/// schedule.
@DataClassName('RoutineRecord')
class Routines extends Table with OwnedRecord {
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// The room or area: "Kitchen", "Yard".
  TextColumn get area => text().nullable()();
  TextColumn get frequency =>
      text().map(routineFrequencyConverter).withDefault(Constant(RoutineFrequency.daily.wire))();

  /// Weekly routines' days: 1 (Monday) to 7 (Sunday).
  TextColumn get days => text().map(const IntListConverter()).withDefault(const Constant('[]'))();

  /// Monthly routines' day of the month (1 to 31); null for the 1st.
  IntColumn get dayOfMonth => integer().nullable()();

  /// Seasonal routines' seasons: spring, summer, fall, winter.
  TextColumn get seasons => text().map(const IdListConverter()).withDefault(const Constant('[]'))();

  /// The family member it is assigned to.
  TextColumn get personId => text().nullable()();
  TextColumn get notes => text().nullable()();
  RealColumn get sortOrder => real().withDefault(const Constant(0))();
}

/// Each day a routine was done (the server's `routine_completions`
/// collection). The id is worked out from the routine and the day, so a
/// day is recorded once even from two devices.
@DataClassName('RoutineCompletionRecord')
class RoutineCompletions extends Table with OwnedRecord {
  TextColumn get routineId => text()();
  TextColumn get date => text().map(const LocalDateConverter())();
}

/// Things in the home (the server's `inventory_items` collection), shown
/// once the inventory is turned on in Settings.
@DataClassName('InventoryItemRecord')
class InventoryItems extends Table with OwnedRecord {
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// Where it is: "Garage", "Kitchen".
  TextColumn get location => text().nullable()();
  IntColumn get quantity => integer().nullable()();
  TextColumn get purchaseDate => text().map(const LocalDateConverter()).nullable()();

  /// What it cost, in whole cents.
  IntColumn get priceCents => integer().nullable()();
  TextColumn get warrantyEnd => text().map(const LocalDateConverter()).nullable()();

  /// The receipt's name and type as picked.
  TextColumn get receiptName => text().nullable()();
  TextColumn get receiptType => text().nullable()();

  /// The receipt's server file name ('' for none or until uploaded).
  TextColumn get receipt => text().withDefault(const Constant(''))();
  TextColumn get notes => text().nullable()();
}
