import 'dart:math';

import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/record_codec.dart';

/// What the writer needs to know about the current session. Provided by
/// SyncController; repositories never see it.
abstract interface class WriteContext {
  /// The owner for new records: the account id, or the local profile id.
  /// Throws StateError when no planner is open.
  String get ownerId;

  /// Whether changes are queued for a server (false in device-only mode).
  bool get tracksChanges;

  /// Called after every write, so a sync can be scheduled.
  void localChanged();
}

/// The only way repositories change synced data.
///
/// Every change writes the record and, when there's a server, its outbox
/// entry in one transaction: either both are saved or neither is.
class LocalWriter {
  LocalWriter(
    this._db,
    this._context, {
    DateTime Function()? clock,
    Random? random,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure(),
       _codec = RecordCodec(_db);

  final AppDatabase _db;
  final WriteContext _context;
  final DateTime Function() _clock;
  final Random _random;
  final RecordCodec _codec;

  /// Adds a record and returns its id. [values] holds the table's own
  /// columns; the base columns (owner, times, sync state) are set here.
  /// A new id is made unless [id] is given.
  Future<String> insert<T extends Table, D>(
    TableInfo<T, D> table,
    Insertable<D> values, {
    String? id,
  }) async {
    final recordId = id ?? newLocalId(_random);
    if (!isValidId(recordId)) {
      throw ArgumentError.value(recordId, 'id', 'Not a valid record id');
    }
    final tracks = _context.tracksChanges;
    final owner = _context.ownerId;
    final columns = {
      ...values.toColumns(false),
      'id': Variable<String>(recordId),
      'owner': Variable<String>(owner),
      'deleted': const Variable<bool>(false),
      'client_updated': Variable<DateTime>(_now()),
      'server_updated': const Variable<DateTime>(null),
      'sync_state': Variable<String>(_stateFor(tracks)),
    };
    await _db.transaction(() async {
      await _db.into(table).insert(RawValuesInsertable(columns));
      if (tracks) await enqueue(_db, table.actualTableName, recordId);
    });
    _context.localChanged();
    return recordId;
  }

  /// Changes some of a record's own columns. Throws StateError if there is
  /// no such record.
  Future<void> update<T extends Table, D>(
    TableInfo<T, D> table,
    String id,
    Insertable<D> values,
  ) async {
    final tracks = _context.tracksChanges;
    final columns = {
      ...values.toColumns(false),
      'client_updated': Variable<DateTime>(_now()),
      'sync_state': Variable<String>(_stateFor(tracks)),
    }..removeWhere((key, _) => const {'id', 'owner', 'deleted'}.contains(key));
    await _db.transaction(() async {
      final changed = await (_db.update(table)
            ..where((_) => RecordCodec.idColumn(table).equals(id) &
                RecordCodec.deletedColumn(table).equals(false)))
          .write(RawValuesInsertable(columns));
      if (changed == 0) throw StateError('No ${table.actualTableName} record $id.');
      if (tracks) await enqueue(_db, table.actualTableName, id);
    });
    _context.localChanged();
  }

  /// Deletes a record. With a server it is marked deleted until the
  /// deletion has been sent (so other devices learn about it); in
  /// device-only mode it is removed at once.
  Future<void> delete<T extends Table, D>(TableInfo<T, D> table, String id) async {
    final tracks = _context.tracksChanges;
    final name = table.actualTableName;
    await _db.transaction(() async {
      if (tracks) {
        final changed = await _codec.update(table, id, {
          'deleted': true,
          'client_updated': _now(),
          'sync_state': SyncState.pending.name,
        });
        if (changed > 0) await enqueue(_db, name, id);
      } else {
        await _codec.deleteRow(table, id);
      }
      await (_db.delete(_db.pendingFiles)
            ..where((f) => f.collection.equals(name) & f.recordId.equals(id)))
          .go();
    });
    _context.localChanged();
  }

  /// Attaches a file to a record's file [field]. The bytes wait in the
  /// database until they are uploaded (straight after the record reaches
  /// the server). A newer file for the same field replaces a waiting one.
  Future<void> attachFile<T extends Table, D>(
    TableInfo<T, D> table,
    String id, {
    required String field,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final name = table.actualTableName;
    await _db.transaction(() async {
      final changed = await _codec.update(table, id, {
        field: fileName,
        'client_updated': _now(),
        'sync_state': _stateFor(_context.tracksChanges),
      });
      if (changed == 0) throw StateError('No $name record $id.');
      await (_db.delete(_db.pendingFiles)..where(
            (f) =>
                f.collection.equals(name) &
                f.recordId.equals(id) &
                f.field.equals(field),
          ))
          .go();
      await _db
          .into(_db.pendingFiles)
          .insert(
            PendingFilesCompanion.insert(
              collection: name,
              recordId: id,
              field: field,
              fileName: fileName,
              bytes: bytes,
            ),
          );
      if (_context.tracksChanges) await enqueue(_db, name, id);
    });
    _context.localChanged();
  }

  /// Now, in UTC, to the millisecond (the server keeps milliseconds, so
  /// both sides compare the same value).
  DateTime _now() => DateTime.fromMillisecondsSinceEpoch(
    _clock().millisecondsSinceEpoch,
    isUtc: true,
  );

  static String _stateFor(bool tracks) =>
      (tracks ? SyncState.pending : SyncState.synced).name;
}

/// Queues [recordId] to be sent. A record already waiting keeps its place
/// in the queue (so related records go in the order they were made), and a
/// failed attempt is retried after the record changes.
Future<void> enqueue(AppDatabase db, String collection, String recordId) => db
    .into(db.outbox)
    .insert(
      OutboxCompanion.insert(
        collection: collection,
        recordId: recordId,
        queuedAt: DateTime.now().toUtc(),
      ),
      onConflict: DoUpdate(
        (_) => const OutboxCompanion(attempts: Value(0), lastError: Value(null)),
        target: [db.outbox.collection, db.outbox.recordId],
      ),
    );
