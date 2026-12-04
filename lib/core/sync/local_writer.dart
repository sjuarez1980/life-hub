import 'dart:async';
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

/// The edit time given to records the app makes by rule rather than by a
/// person (default categories, the next repeat of a task). Older than any
/// real edit, so:
/// - any change a person made to the same record wins the conflict rule;
/// - two devices that made the same record (same derived id) made the
///   same edit time too, and the server accepts either copy.
final generatedRecordTime = DateTime.utc(2000);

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

  static final _batchKey = Object();

  /// The owner of the open planner (for ids worked out from it). Throws
  /// StateError when no planner is open.
  String get ownerId => _context.ownerId;

  /// Runs [action] in one transaction: every change it makes through this
  /// writer is saved, or none is.
  ///
  /// Changes made inside join this transaction instead of opening nested
  /// ones (drift's browser-lock mode on the web breaks with nested
  /// transactions). The app hears about the changes once, after the
  /// transaction is saved and outside it: anything started from
  /// [WriteContext.localChanged] (such as the sync timer) would otherwise
  /// run inside the closed transaction.
  Future<T> transaction<T>(Future<T> Function() action) async {
    if (Zone.current[_batchKey] is _Batch) return action();
    final batch = _Batch();
    final result = await _db.transaction(
      () => runZoned(action, zoneValues: {_batchKey: batch}),
    );
    if (batch.changed) _context.localChanged();
    return result;
  }

  /// Tells the app about a change: now, or when the writer transaction it
  /// belongs to has been saved.
  void _changed() {
    final batch = Zone.current[_batchKey];
    if (batch is _Batch) {
      batch.changed = true;
    } else {
      _context.localChanged();
    }
  }

  /// Adds a record and returns its id. [values] holds the table's own
  /// columns; the base columns (owner, times, sync state) are set here.
  /// A new id is made unless [id] is given. [clientUpdated] is for records
  /// made by rule (see [generatedRecordTime]); otherwise it is now.
  Future<String> insert<T extends Table, D>(
    TableInfo<T, D> table,
    Insertable<D> values, {
    String? id,
    DateTime? clientUpdated,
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
      'client_updated': Variable<DateTime>(clientUpdated?.toUtc() ?? _now()),
      'server_updated': const Variable<DateTime>(null),
      'sync_state': Variable<String>(_stateFor(tracks)),
    };
    await transaction(() async {
      await _db.into(table).insert(RawValuesInsertable(columns));
      if (tracks) await enqueue(_db, table.actualTableName, recordId);
    });
    _changed();
    return recordId;
  }

  /// Saves a record under a known [id]: adds it, or replaces the row
  /// already there, bringing back a deleted one. [values] should hold every
  /// column the record needs; columns left out go back to their defaults.
  /// For records whose id is worked out (see derivedId) and that may have
  /// been deleted before.
  Future<void> put<T extends Table, D>(
    TableInfo<T, D> table,
    String id,
    Insertable<D> values, {
    DateTime? clientUpdated,
  }) async {
    if (!isValidId(id)) {
      throw ArgumentError.value(id, 'id', 'Not a valid record id');
    }
    final tracks = _context.tracksChanges;
    final columns = {
      ...values.toColumns(false),
      'id': Variable<String>(id),
      'owner': Variable<String>(_context.ownerId),
      'deleted': const Variable<bool>(false),
      'client_updated': Variable<DateTime>(clientUpdated?.toUtc() ?? _now()),
      'sync_state': Variable<String>(_stateFor(tracks)),
    };
    await transaction(() async {
      // Keep what the server last confirmed for a row that is already here.
      final existing = (await _codec.read(table, id))?['server_updated'] as DateTime?;
      await _db
          .into(table)
          .insert(
            RawValuesInsertable({
              ...columns,
              'server_updated': Variable<DateTime>(existing),
            }),
            mode: InsertMode.insertOrReplace,
          );
      if (tracks) await enqueue(_db, table.actualTableName, id);
    });
    _changed();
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
    await transaction(() async {
      final changed = await (_db.update(table)
            ..where((_) => RecordCodec.idColumn(table).equals(id) &
                RecordCodec.deletedColumn(table).equals(false)))
          .write(RawValuesInsertable(columns));
      if (changed == 0) throw StateError('No ${table.actualTableName} record $id.');
      if (tracks) await enqueue(_db, table.actualTableName, id);
    });
    _changed();
  }

  /// Deletes a record. With a server it is marked deleted until the
  /// deletion has been sent (so other devices learn about it); in
  /// device-only mode it is removed at once.
  Future<void> delete<T extends Table, D>(TableInfo<T, D> table, String id) async {
    final tracks = _context.tracksChanges;
    final name = table.actualTableName;
    await transaction(() async {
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
    _changed();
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
    await transaction(() async {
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
    _changed();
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

/// Changes made inside one writer transaction.
class _Batch {
  bool changed = false;
}
