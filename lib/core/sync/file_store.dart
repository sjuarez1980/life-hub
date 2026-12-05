import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';

/// Downloads a stored file: (collection, record id, server file name).
/// Returns null when there is no server to ask.
typedef FileDownloader = Future<Uint8List?> Function(
  String collection,
  String id,
  String fileName,
);

/// The bytes of attached files on this device. Files attached here are kept
/// straight away, so they show offline; files attached on another device
/// are downloaded once (protected files go through the sync backend, which
/// asks for a file token) and kept.
class FileStore {
  FileStore(this._db, this._download);

  final AppDatabase _db;
  final FileDownloader _download;

  /// Keeps [bytes] for a record's file field.
  Future<void> keep(
    String collection,
    String id,
    String field,
    Uint8List bytes,
  ) => _db
      .into(_db.fileCache)
      .insertOnConflictUpdate(
        FileCacheCompanion.insert(
          collection: collection,
          recordId: id,
          field: field,
          bytes: bytes,
        ),
      );

  /// The file's bytes: kept here, waiting to upload, or downloaded now and
  /// kept. Null when there is no file, or it can't be fetched (offline, no
  /// server, or the server refused).
  Future<Uint8List?> read(
    String collection,
    String id,
    String field,
    String serverFileName,
  ) async {
    final kept =
        await (_db.select(_db.fileCache)..where(
              (f) =>
                  f.collection.equals(collection) &
                  f.recordId.equals(id) &
                  f.field.equals(field),
            ))
            .getSingleOrNull();
    if (kept != null) return kept.bytes;
    final waiting =
        await (_db.select(_db.pendingFiles)
              ..where(
                (f) =>
                    f.collection.equals(collection) &
                    f.recordId.equals(id) &
                    f.field.equals(field),
              )
              ..limit(1))
            .getSingleOrNull();
    if (waiting != null) return waiting.bytes;
    if (serverFileName.isEmpty) return null;
    try {
      final bytes = await _download(collection, id, serverFileName);
      if (bytes == null) return null;
      await keep(collection, id, field, bytes);
      return bytes;
    } on Object {
      return null;
    }
  }

  /// Drops the kept bytes of a record's files.
  Future<void> forget(String collection, String id) =>
      (_db.delete(_db.fileCache)..where(
            (f) => f.collection.equals(collection) & f.recordId.equals(id),
          ))
          .go();
}
