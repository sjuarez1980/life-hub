import 'package:drift/drift.dart';
import 'package:life_hub/core/database/tables.dart';
import 'package:life_hub/features/tasks/data/task_tables.dart';

/// The unit of a maintenance interval: every N days, weeks, months or
/// years. [wire] is the stored value.
enum IntervalUnit {
  days('days', 'day', 'days'),
  weeks('weeks', 'week', 'weeks'),
  months('months', 'month', 'months'),
  years('years', 'year', 'years');

  const IntervalUnit(this.wire, this.one, this.many);

  final String wire;

  /// "month" and "months", for "Every month" and "Every 3 months".
  final String one;
  final String many;
}

String _intervalUnitWire(IntervalUnit u) => u.wire;

const intervalUnitConverter = WireEnumConverter<IntervalUnit>(
  IntervalUnit.values,
  _intervalUnitWire,
);

/// Recurring home jobs (the server's `maintenance_items` collection):
/// furnace filter, gutters, smoke detectors.
@DataClassName('MaintenanceItemRecord')
class MaintenanceItems extends Table with OwnedRecord {
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// How often: every [intervalCount] [intervalUnit].
  IntColumn get intervalCount => integer().withDefault(const Constant(1))();
  TextColumn get intervalUnit =>
      text().map(intervalUnitConverter).withDefault(Constant(IntervalUnit.years.wire))();

  /// The latest day it was done.
  TextColumn get lastCompleted => text().map(const LocalDateConverter()).nullable()();

  /// When it is next due: worked out from [lastCompleted] and the
  /// interval, or the first due day for something never done here.
  TextColumn get nextDue => text().map(const LocalDateConverter()).nullable()();
  TextColumn get providerName => text().nullable()();
  TextColumn get providerPhone => text().nullable()();
  TextColumn get notes => text().nullable()();

  /// The starter checklist entry it came from, if any.
  TextColumn get starterKey => text().nullable()();
}

/// Each time a maintenance item was done (the server's `maintenance_logs`
/// collection).
@DataClassName('MaintenanceLogRecord')
class MaintenanceLogs extends Table with OwnedRecord {
  TextColumn get itemId => text()();
  TextColumn get date => text().map(const LocalDateConverter())();

  /// What it cost, in whole cents; null when not recorded.
  IntColumn get costCents => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

/// Receipts for a maintenance item (the server's `maintenance_receipts`
/// collection), each one file. [logId] links one to the history entry it
/// came with.
@DataClassName('MaintenanceReceiptRecord')
class MaintenanceReceipts extends Table with OwnedRecord {
  TextColumn get itemId => text()();
  TextColumn get logId => text().nullable()();

  /// The file's name as picked.
  TextColumn get name => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get size => integer().nullable()();

  /// The server's file name ('' until uploaded).
  TextColumn get file => text().withDefault(const Constant(''))();
}
