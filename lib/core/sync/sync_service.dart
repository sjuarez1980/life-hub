import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/record_codec.dart';
import 'package:life_hub/core/sync/sync_backend.dart';
import 'package:life_hub/core/sync/sync_status.dart';

/// Writes a line to the debug log (conflicts and failures). Silent in
/// release builds.
void debugSyncLog(String message) {
  if (kDebugMode) debugPrint('[sync] $message');
}

/// Sends local changes and fetches server changes, through whichever
/// [SyncBackend] is active.
///
/// One run: push the outbox in order, upload waiting files, then pull every
/// synced collection from its cursor. Runs never overlap; asking for a sync
/// during a run queues exactly one more.
///
/// Conflict rule (the newer edit wins): records are compared by
/// `client_updated`, the time the edit was made on a device. On a tie the
/// server's copy is kept.
class SyncService {
  SyncService({
    required this._db,
    required this._backend,
    this._pageSize = 200,
    this._log = debugSyncLog,
  }) : _codec = RecordCodec(_db);

  final AppDatabase _db;
  final SyncBackend _backend;
  final int _pageSize;
  final void Function(String message) _log;
  final RecordCodec _codec;

  final ValueNotifier<SyncStatus> status = ValueNotifier(SyncStatus.idle);

  Future<void>? _running;
  bool _again = false;
  bool _retryFailed = false;
  bool _closed = false;

  SyncBackend get backend => _backend;

  /// True once a run has pulled every collection to the end (or, without a
  /// server, once a run has happened: there is nothing to pull).
  bool get pulledEverything => _pulledEverything;
  bool _pulledEverything = false;

  /// Runs a full sync. If one is already running, another follows it and
  /// the returned future completes after both. [retryFailed] also resends
  /// changes the server refused before.
  Future<void> sync({bool retryFailed = false}) {
    _retryFailed |= retryFailed;
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    final run = _loop();
    _running = run;
    return run.whenComplete(() => _running = null);
  }

  /// Stops scheduling; a run in progress finishes.
  void close() => _closed = true;

  Future<void> _loop() async {
    do {
      _again = false;
      if (_closed) return;
      await _once();
    } while (_again);
  }

  Future<void> _once() async {
    if (!_backend.tracksChanges) {
      status.value = SyncStatus.deviceOnly;
      _pulledEverything = true;
      return;
    }
    try {
      status.value = SyncStatus(SyncPhase.syncing, pending: await _pendingCount());
      if (_retryFailed) {
        _retryFailed = false;
        await _clearFailures();
      }
      await pushOutbox();
      await uploadFiles();
      for (final table in _db.syncedTables) {
        if (_closed) return;
        await pull(table.actualTableName);
      }
      _pulledEverything = true;
      status.value = await _settledStatus();
    } on SyncOffline catch (error) {
      _log('offline: ${error.cause}');
      await _report(SyncPhase.offline);
    } on SyncUnauthorized {
      await _report(SyncPhase.error, 'Your session has ended. Please sign in again.');
      if (!_closed) rethrow;
    } on Object catch (error, stack) {
      // After close (sign-out, app shutdown) the database may be gone; a
      // run that was in progress just stops.
      if (_closed) return;
      _log('failed: $error\n$stack');
      await _report(SyncPhase.error, "Couldn't sync. Try again in a moment.");
    }
  }

  /// Sets the status, with the pending count when it can still be read.
  Future<void> _report(SyncPhase phase, [String? message]) async {
    var pending = status.value.pending;
    try {
      pending = await _pendingCount();
    } on Object {
      // Database closed (sign-out): keep the last count.
    }
    status.value = SyncStatus(phase, message: message, pending: pending);
  }

  /// Sends every waiting change, oldest first. [onProgress] reports how
  /// many of the changes waiting at the start have been handled.
  /// Throws [SyncOffline] (stopping where it got to) or [SyncUnauthorized].
  Future<void> pushOutbox({void Function(int done, int total)? onProgress}) async {
    final total = await _db.outbox.count(
      where: (o) => o.lastError.isNull(),
    ).getSingle();
    var done = 0;
    onProgress?.call(done, total);
    // Each entry is tried at most twice per run (a second time only if the
    // record changed while it was being sent).
    final tries = <int, int>{};
    while (true) {
      final batch =
          await (_db.select(_db.outbox)
                ..where((o) => o.lastError.isNull())
                ..orderBy([(o) => OrderingTerm.asc(o.seq)])
                ..limit(50))
              .get();
      final next = batch.where((e) => (tries[e.seq] ?? 0) < 2).toList();
      if (next.isEmpty) break;
      for (final entry in next) {
        tries[entry.seq] = (tries[entry.seq] ?? 0) + 1;
        final finished = await _pushEntry(entry);
        if (finished) onProgress?.call(++done, total < done ? done : total);
      }
    }
  }

  /// Returns true when the entry is finished (sent, or refused).
  Future<bool> _pushEntry(OutboxEntry entry) async {
    final table = _db.syncedTable(entry.collection);
    final local = table == null ? null : await _codec.read(table, entry.recordId);
    if (table == null || local == null) {
      await _deleteEntry(entry.seq);
      return true;
    }
    final sentEdit = local['client_updated'] as DateTime?;
    final result = await _backend.push(entry.collection, _codec.toServer(table, local));

    switch (result) {
      case Pushed(:final record):
        return _db.transaction(() async {
          final now = await _codec.read(table, entry.recordId);
          if (now == null) {
            await _deleteEntry(entry.seq);
            return true;
          }
          final unchanged = now['client_updated'] == sentEdit;
          if (unchanged && now['deleted'] == true) {
            // The deletion reached the server; nothing left to keep here.
            await _codec.deleteRow(table, entry.recordId);
          } else {
            await _codec.update(table, entry.recordId, {
              'server_updated': parseServerTime(record['updated']),
              if (unchanged) 'sync_state': SyncState.synced.name,
            });
          }
          // Edited again while this was being sent: keep the entry so the
          // newer version goes next.
          if (unchanged) await _deleteEntry(entry.seq);
          return unchanged;
        });
      case StaleWrite(:final current):
        _log(
          'conflict in ${entry.collection}/${entry.recordId}: the server has '
          'a newer edit (${current['client_updated']}) than this device '
          '($sentEdit); keeping the server copy',
        );
        await _db.transaction(() async {
          await _applyServerCopy(table, current);
          await _deleteEntry(entry.seq);
        });
        return true;
      case Rejected(:final message):
        _log('rejected ${entry.collection}/${entry.recordId}: $message');
        await _db.transaction(() async {
          await (_db.update(_db.outbox)..where((o) => o.seq.equals(entry.seq)))
              .write(
                OutboxCompanion(
                  attempts: Value(entry.attempts + 1),
                  lastError: Value(message),
                ),
              );
          await _codec.update(table, entry.recordId, {
            'sync_state': SyncState.error.name,
          });
        });
        return true;
    }
  }

  /// Uploads files attached on this device, once their record is on the
  /// server. Throws [SyncOffline] or [SyncUnauthorized].
  Future<void> uploadFiles() async {
    final waiting =
        await (_db.select(_db.pendingFiles)
              ..where((f) => f.lastError.isNull())
              ..orderBy([(f) => OrderingTerm.asc(f.seq)]))
            .get();
    for (final file in waiting) {
      final table = _db.syncedTable(file.collection);
      final local = table == null ? null : await _codec.read(table, file.recordId);
      if (table == null || local == null || local['deleted'] == true) {
        await (_db.delete(_db.pendingFiles)..where((f) => f.seq.equals(file.seq))).go();
        continue;
      }
      // The record must reach the server first.
      if (local['server_updated'] == null) continue;
      try {
        final record = await _backend.uploadFile(
          FileUpload(
            collection: file.collection,
            recordId: file.recordId,
            field: file.field,
            fileName: file.fileName,
            bytes: file.bytes,
          ),
        );
        await _db.transaction(() async {
          await _codec.update(table, file.recordId, {
            file.field: _codec.fromServer(table, record)[file.field],
            'server_updated': parseServerTime(record['updated']),
          });
          await (_db.delete(_db.pendingFiles)..where((f) => f.seq.equals(file.seq)))
              .go();
        });
      } on SyncOffline {
        rethrow;
      } on SyncUnauthorized {
        rethrow;
      } on Object catch (error) {
        _log('file upload failed ${file.collection}/${file.recordId}: $error');
        await (_db.update(_db.pendingFiles)..where((f) => f.seq.equals(file.seq)))
            .write(
              PendingFilesCompanion(
                attempts: Value(file.attempts + 1),
                lastError: Value('$error'),
              ),
            );
      }
    }
  }

  /// Fetches everything in [collection] changed since its cursor, page by
  /// page. Each page and the cursor after it are saved together, so an
  /// interrupted pull resumes where it stopped. Throws [SyncOffline] or
  /// [SyncUnauthorized].
  Future<void> pull(String collection) async {
    final table = _db.syncedTable(collection);
    if (table == null) throw ArgumentError.value(collection, 'collection');
    var cursor = await readCursor(collection);
    while (true) {
      final page = await _backend.pull(collection, cursor, limit: _pageSize);
      if (page.records.isEmpty) break;
      await _db.transaction(() async {
        for (final record in page.records) {
          await _applyPulled(table, record);
        }
        final last = page.records.last;
        cursor = SyncCursor(
          updated: last['updated'] as String,
          id: last['id'] as String,
        );
        await _db
            .into(_db.syncCursors)
            .insertOnConflictUpdate(
              SyncCursorsCompanion.insert(
                collection: collection,
                updated: cursor!.updated,
                lastId: cursor!.id,
              ),
            );
      });
      if (!page.hasMore) break;
    }
  }

  /// Where the pull of [collection] has got to, or null for "from the start".
  Future<SyncCursor?> readCursor(String collection) async {
    final row = await (_db.select(
      _db.syncCursors,
    )..where((c) => c.collection.equals(collection))).getSingleOrNull();
    return row == null ? null : SyncCursor(updated: row.updated, id: row.lastId);
  }

  /// Applies a pulled record, keeping a newer local edit that hasn't been
  /// sent yet.
  Future<void> _applyPulled(
    TableInfo<Table, Object?> table,
    ServerRecord record,
  ) async {
    final collection = table.actualTableName;
    final id = record['id'] as String;
    final entry = await (_db.select(_db.outbox)
          ..where((o) => o.collection.equals(collection) & o.recordId.equals(id)))
        .getSingleOrNull();
    if (entry != null) {
      final local = await _codec.read(table, id);
      final localEdit = local?['client_updated'] as DateTime?;
      final serverEdit = parseServerTime(record['client_updated']);
      if (local != null &&
          localEdit != null &&
          (serverEdit == null || localEdit.isAfter(serverEdit))) {
        _log(
          'conflict in $collection/$id: this device has a newer edit '
          '($localEdit) than the server ($serverEdit); keeping it',
        );
        await _codec.update(table, id, {
          'server_updated': parseServerTime(record['updated']),
        });
        return;
      }
      if (local != null) {
        _log(
          'conflict in $collection/$id: the server has a newer edit '
          '($serverEdit) than this device ($localEdit); keeping the server copy',
        );
      }
      await _deleteEntry(entry.seq);
    }
    await _applyServerCopy(table, record);
  }

  /// Makes the local row match the server's copy (removing it if deleted).
  Future<void> _applyServerCopy(
    TableInfo<Table, Object?> table,
    ServerRecord record,
  ) async {
    final id = record['id'] as String;
    if (record['deleted'] == true) {
      await _codec.deleteRow(table, id);
      await (_db.delete(_db.pendingFiles)..where(
            (f) =>
                f.collection.equals(table.actualTableName) & f.recordId.equals(id),
          ))
          .go();
    } else {
      final values = _codec.fromServer(table, record);
      // A file still waiting to upload keeps its local name.
      final waiting = await (_db.select(_db.pendingFiles)..where(
            (f) =>
                f.collection.equals(table.actualTableName) & f.recordId.equals(id),
          ))
          .get();
      for (final file in waiting) {
        values.remove(file.field);
      }
      await _codec.write(table, values);
    }
  }

  Future<void> _deleteEntry(int seq) =>
      (_db.delete(_db.outbox)..where((o) => o.seq.equals(seq))).go();

  Future<void> _clearFailures() => _db.transaction(() async {
    await (_db.update(_db.outbox)..where((o) => o.lastError.isNotNull())).write(
      const OutboxCompanion(lastError: Value(null)),
    );
    await (_db.update(_db.pendingFiles)..where((f) => f.lastError.isNotNull()))
        .write(const PendingFilesCompanion(lastError: Value(null)));
  });

  Future<int> _pendingCount() => _db.unsyncedChangeCount();

  Future<SyncStatus> _settledStatus() async {
    final failed =
        await _db.outbox.count(where: (o) => o.lastError.isNotNull()).getSingle() +
        await _db.pendingFiles
            .count(where: (f) => f.lastError.isNotNull())
            .getSingle();
    final pending = await _pendingCount();
    if (failed > 0) {
      return SyncStatus(
        SyncPhase.error,
        message: failed == 1
            ? "1 change couldn't be saved on the server."
            : "$failed changes couldn't be saved on the server.",
        pending: pending,
      );
    }
    return SyncStatus(SyncPhase.synced, pending: pending);
  }
}
