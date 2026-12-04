import 'package:drift/drift.dart';
import 'package:life_hub/core/database/local_data.dart';
import 'package:life_hub/core/database/tables.dart';

export 'package:life_hub/core/database/tables.dart';

part 'app_database.g.dart';

/// The local database. Screens read only from here; writes go through
/// LocalWriter (lib/core/sync/local_writer.dart), which also queues them
/// for the server.
@DriftDatabase(tables: [SyncProbe, Outbox, SyncCursors, PendingFiles, SyncMeta])
class AppDatabase extends _$AppDatabase implements LocalData {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  /// Every table that syncs with the server. Each table's name is its
  /// server collection's name. Add new synced tables here.
  List<TableInfo<Table, Object?>> get syncedTables => [syncProbe];

  /// File fields per collection. They hold the server's file name and
  /// change only through file uploads, never in a pushed record (the
  /// server refuses a file name it didn't store itself).
  static const fileFields = {
    'sync_probe': {'attachment'},
  };

  /// The synced table for a collection name, or null.
  TableInfo<Table, Object?>? syncedTable(String collection) {
    for (final table in syncedTables) {
      if (table.actualTableName == collection) return table;
    }
    return null;
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  @override
  Future<int> unsyncedChangeCount() async {
    final records = await outbox.count().getSingle();
    final files = await pendingFiles.count().getSingle();
    return records + files;
  }

  @override
  Future<void> clearAll() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });

  /// A value from [SyncMeta], or null.
  Future<String?> readMeta(String key) async {
    final row = await (select(
      syncMeta,
    )..where((m) => m.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Sets (or, with null, removes) a [SyncMeta] value.
  Future<void> writeMeta(String key, String? value) async {
    if (value == null) {
      await (delete(syncMeta)..where((m) => m.key.equals(key))).go();
    } else {
      await into(
        syncMeta,
      ).insertOnConflictUpdate(SyncMetaCompanion.insert(key: key, value: value));
    }
  }
}
