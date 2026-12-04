import 'package:drift/drift.dart';

/// Where a record stands with the server.
enum SyncState {
  /// Matches the server (or there is no server: device-only mode).
  synced,

  /// Changed on this device; waiting to be sent.
  pending,

  /// The server refused the last change; see the outbox entry's error.
  error,
}

/// The base columns of every synced table, matching the backend's
/// createOwnedCollection() convention (backend/pb_hooks/lib/owned_collection.js).
///
/// Column names are the server's field names, so the sync engine can move
/// records between the two without per-table code. A synced table's own
/// columns must use the server's field names too.
mixin OwnedRecord on Table {
  /// 15 characters, a–z and 0–9, made on the device (see newLocalId) so
  /// PocketBase accepts it as the record id.
  TextColumn get id => text().withLength(min: 15, max: 15)();

  /// The account id, or the local profile id in device-only mode.
  TextColumn get owner => text()();

  /// Soft delete: the record stays until the deletion has reached the
  /// server, so other devices learn about it.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  /// When this record last changed on a device (UTC).
  DateTimeColumn get clientUpdated => dateTime()();

  /// The server's `updated` time when this device last saw the record
  /// (UTC); null until it has reached the server.
  DateTimeColumn get serverUpdated => dateTime().nullable()();

  TextColumn get syncState =>
      textEnum<SyncState>().withDefault(Constant(SyncState.pending.name))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A tiny table used to prove sync end to end (debug Sync Probe screen).
@DataClassName('SyncProbeRecord')
class SyncProbe extends Table with OwnedRecord {
  TextColumn get title => text().withLength(min: 1, max: 200)();

  /// The server file name of the optional attachment ('' when none).
  TextColumn get attachment => text().withDefault(const Constant(''))();
}

/// Changes waiting to be sent, in order. One entry per record: the push
/// sends the record as it is at that moment, so several edits made while
/// offline become one request.
@DataClassName('OutboxEntry')
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get collection => text()();
  TextColumn get recordId => text()();
  DateTimeColumn get queuedAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {collection, recordId},
  ];
}

/// How far each collection has been pulled: the last record's server
/// `updated` (exactly as the server wrote it) and id.
@DataClassName('SyncCursorRow')
class SyncCursors extends Table {
  TextColumn get collection => text()();
  TextColumn get updated => text()();
  TextColumn get lastId => text()();

  @override
  Set<Column<Object>> get primaryKey => {collection};
}

/// Files attached on this device that haven't been uploaded yet. Kept in
/// the database so it works the same on the web.
@DataClassName('PendingFile')
class PendingFiles extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get collection => text()();
  TextColumn get recordId => text()();
  TextColumn get field => text()();
  TextColumn get fileName => text()();
  BlobColumn get bytes => blob()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
}

/// Small settings that must change in the same transaction as data (for
/// example the connect-to-a-server stage).
@DataClassName('SyncMetaEntry')
class SyncMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
