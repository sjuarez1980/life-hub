import 'dart:typed_data';

/// A record as the server stores it: field name to JSON value. Always has
/// `id`, `updated` (the server's change time, used as the pull cursor) and
/// the base fields (`owner`, `deleted`, `client_updated`).
typedef ServerRecord = Map<String, dynamic>;

/// Where a pull left off in one collection: the last record's `updated`,
/// exactly as the server wrote it, and its id (to break ties between
/// records changed in the same millisecond).
class SyncCursor {
  const SyncCursor({required this.updated, required this.id});

  final String updated;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is SyncCursor && other.updated == updated && other.id == id;

  @override
  int get hashCode => Object.hash(updated, id);

  @override
  String toString() => 'SyncCursor($updated, $id)';
}

/// One page of changes, oldest first (by `updated`, then id).
class PullPage {
  const PullPage(this.records, {required this.hasMore});

  final List<ServerRecord> records;

  /// Whether more records come after this page.
  final bool hasMore;
}

/// What happened to a pushed record.
sealed class PushResult {
  const PushResult();
}

/// The server accepted the record; [record] is what it now stores.
class Pushed extends PushResult {
  const Pushed(this.record);
  final ServerRecord record;
}

/// The server already has a newer change to this record (the newer edit
/// wins); [current] is the server's copy.
class StaleWrite extends PushResult {
  const StaleWrite(this.current);
  final ServerRecord current;
}

/// The server refused the record (for example a value it doesn't allow).
/// Sending it again won't help until the record changes.
class Rejected extends PushResult {
  const Rejected(this.message);
  final String message;
}

/// The server can't be reached right now. Sync stops and tries again later.
class SyncOffline implements Exception {
  const SyncOffline([this.cause]);
  final Object? cause;

  @override
  String toString() => 'SyncOffline($cause)';
}

/// The session is no longer accepted by the server.
class SyncUnauthorized implements Exception {
  const SyncUnauthorized();
}

/// A file to attach to a record's file field.
class FileUpload {
  const FileUpload({
    required this.collection,
    required this.recordId,
    required this.field,
    required this.fileName,
    required this.bytes,
  });

  final String collection;
  final String recordId;
  final String field;
  final String fileName;
  final Uint8List bytes;
}

/// Everything the app needs from wherever the data is synced to.
///
/// Repositories and screens never see this; only the sync service and the
/// connect-to-a-server flow use it. The PocketBase server is one
/// implementation; device-only mode uses [NoSyncBackend]; another store
/// (for example Google Drive) can be added by implementing this.
abstract interface class SyncBackend {
  /// Whether local changes should be queued for this backend. False for
  /// device-only mode, so the outbox stays empty.
  bool get tracksChanges;

  /// Creates or updates [record] (by its id). Deletes are updates with
  /// `deleted: true`. Throws [SyncOffline] or [SyncUnauthorized].
  Future<PushResult> push(String collection, ServerRecord record);

  /// Records in [collection] changed after [after] (everything when null),
  /// oldest first, at most [limit]. Includes deleted records. Throws
  /// [SyncOffline] or [SyncUnauthorized].
  Future<PullPage> pull(String collection, SyncCursor? after, {int limit = 200});

  /// Names of collections that changed on the server, as they change, while
  /// listened to. Empty when the backend has no live updates.
  Stream<String> changes(List<String> collections);

  /// Attaches a file to a record that already exists on the server, and
  /// returns the record as the server now stores it (with the stored file
  /// name, which may differ from the one sent).
  Future<ServerRecord> uploadFile(FileUpload file);

  /// The bytes of a file stored on a record.
  Future<Uint8List> downloadFile(String collection, String recordId, String fileName);

  /// Whether the signed-in account has any records in [collections]
  /// (deleted ones don't count).
  Future<bool> hasAnyData(List<String> collections);

  /// Stops live updates and releases resources.
  Future<void> close();
}

/// Device-only mode: there is nowhere to sync to. Never touches the network.
class NoSyncBackend implements SyncBackend {
  const NoSyncBackend();

  @override
  bool get tracksChanges => false;

  @override
  Future<PushResult> push(String collection, ServerRecord record) async =>
      Pushed(record);

  @override
  Future<PullPage> pull(
    String collection,
    SyncCursor? after, {
    int limit = 200,
  }) async => const PullPage([], hasMore: false);

  @override
  Stream<String> changes(List<String> collections) => const Stream.empty();

  @override
  Future<ServerRecord> uploadFile(FileUpload file) async => {
    'id': file.recordId,
    file.field: file.fileName,
  };

  @override
  Future<Uint8List> downloadFile(
    String collection,
    String recordId,
    String fileName,
  ) => throw UnsupportedError('Files stay on this device in device-only mode.');

  @override
  Future<bool> hasAnyData(List<String> collections) async => false;

  @override
  Future<void> close() async {}
}
