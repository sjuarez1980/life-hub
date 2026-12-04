import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/local_writer.dart';

/// Reads and changes `sync_probe` records, the debug-only table used to
/// prove sync end to end. Like every repository: reads come from the local
/// database, changes go through [LocalWriter], and it never knows which
/// sync backend (if any) is active.
class SyncProbeRepository {
  SyncProbeRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// Records that aren't deleted, newest first; updates as they change.
  Stream<List<SyncProbeRecord>> watchAll() =>
      (_db.select(_db.syncProbe)
            ..where((p) => p.deleted.equals(false))
            ..orderBy([
              (p) => OrderingTerm.desc(p.clientUpdated),
              (p) => OrderingTerm.asc(p.id),
            ]))
          .watch();

  Future<String> add(String title) => _writer.insert(
    _db.syncProbe,
    SyncProbeCompanion(title: Value(title.trim())),
  );

  Future<void> rename(String id, String title) => _writer.update(
    _db.syncProbe,
    id,
    SyncProbeCompanion(title: Value(title.trim())),
  );

  Future<void> delete(String id) => _writer.delete(_db.syncProbe, id);

  Future<void> attach(String id, String fileName, Uint8List bytes) =>
      _writer.attachFile(
        _db.syncProbe,
        id,
        field: 'attachment',
        fileName: fileName,
        bytes: bytes,
      );
}
