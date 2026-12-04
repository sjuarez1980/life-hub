import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/record_codec.dart';
import 'package:life_hub/core/sync/sync_backend.dart';

/// An in-memory database for tests.
AppDatabase memoryDatabase() => AppDatabase(NativeDatabase.memory());

/// A pretend server shared by any number of [FakeSyncBackend]s ("devices").
/// It follows the real server's rules: records are created with the id sent,
/// `updated` is set on every write, an update older than the stored edit is
/// refused (409), and pulls page by (updated, id).
class FakeSyncServer {
  FakeSyncServer({this.tick = const Duration(milliseconds: 1)});

  /// How far the server clock moves per write. Zero makes every record share
  /// one `updated` value (to test ties at page edges).
  Duration tick;

  DateTime _clock = DateTime.utc(2026, 12, 4, 10);
  final collections = <String, Map<String, ServerRecord>>{};

  /// Every push the server accepted, as (collection, id).
  final accepted = <(String, String)>[];

  /// Every create (to check nothing is sent twice as new).
  final creates = <(String, String)>[];

  /// Files stored: "collection/id/field" to (name, bytes).
  final files = <String, (String, Uint8List)>{};

  final _changes = StreamController<String>.broadcast();

  Map<String, ServerRecord> collection(String name) =>
      collections.putIfAbsent(name, () => {});

  /// Records that aren't deleted.
  List<ServerRecord> live(String name) =>
      collection(name).values.where((r) => r['deleted'] != true).toList();

  String _stamp() {
    _clock = _clock.add(tick);
    // PocketBase's format: "2026-12-04 10:20:00.123Z".
    return _clock.toIso8601String().replaceFirst('T', ' ');
  }

  /// Changes a record directly on the server (as another device would).
  ServerRecord put(String name, ServerRecord record) {
    final stored = {...record, 'updated': _stamp()};
    collection(name)[record['id'] as String] = stored;
    _changes.add(name);
    return stored;
  }

  PushResult _push(String name, ServerRecord record) {
    final id = record['id'] as String;
    final existing = collection(name)[id];
    // Like PocketBase: a file field can't be set to a name it didn't store.
    for (final field in AppDatabase.fileFields[name] ?? const <String>{}) {
      final value = record[field];
      if (value is String && value.isNotEmpty && value != existing?[field]) {
        return Rejected('Failed to ${existing == null ? 'create' : 'update'} record.');
      }
    }
    if (existing != null) {
      final incoming = parseServerTime(record['client_updated']);
      final stored = parseServerTime(existing['client_updated']);
      if (incoming != null && stored != null && incoming.isBefore(stored)) {
        return StaleWrite(Map.of(existing));
      }
    } else {
      creates.add((name, id));
    }
    accepted.add((name, id));
    return Pushed(Map.of(put(name, {...?existing, ...record})));
  }

  PullPage _pull(String name, SyncCursor? after, int limit) {
    final all = collection(name).values.toList()
      ..sort((a, b) {
        final byTime = (a['updated'] as String).compareTo(b['updated'] as String);
        return byTime != 0 ? byTime : (a['id'] as String).compareTo(b['id'] as String);
      });
    final newer = all.where((r) {
      if (after == null) return true;
      final c = (r['updated'] as String).compareTo(after.updated);
      return c > 0 || (c == 0 && (r['id'] as String).compareTo(after.id) > 0);
    }).take(limit).map(Map<String, dynamic>.of).toList();
    return PullPage(newer, hasMore: newer.length == limit);
  }
}

/// One device's connection to a [FakeSyncServer].
class FakeSyncBackend implements SyncBackend {
  FakeSyncBackend(this.server);

  final FakeSyncServer server;

  /// While true every call fails as if the network were down.
  bool offline = false;

  /// After this many more successful pushes, the connection drops.
  int? pushesBeforeOffline;

  /// After this many more successful pulls, the connection drops.
  int? pullsBeforeOffline;

  /// Records the server refuses, by id, with this message.
  final refuse = <String, String>{};

  /// Runs after the server has accepted a push, before the answer arrives.
  Future<void> Function()? afterServerAccepts;

  int pushes = 0;
  int pulls = 0;
  final _pullsByCollection = <String, int>{};
  bool closed = false;

  /// Pull requests made for [collection].
  int pullsOf(String collection) => _pullsByCollection[collection] ?? 0;

  void _check() {
    if (offline) throw const SyncOffline('fake offline');
  }

  @override
  bool get tracksChanges => true;

  @override
  Future<PushResult> push(String collection, ServerRecord record) async {
    _check();
    final left = pushesBeforeOffline;
    if (left != null) {
      if (left <= 0) {
        offline = true;
        throw const SyncOffline('fake connection dropped');
      }
      pushesBeforeOffline = left - 1;
    }
    pushes++;
    final message = refuse[record['id']];
    if (message != null) return Rejected(message);
    final result = server._push(collection, record);
    final hook = afterServerAccepts;
    if (hook != null) {
      afterServerAccepts = null;
      await hook();
    }
    return result;
  }

  @override
  Future<PullPage> pull(
    String collection,
    SyncCursor? after, {
    int limit = 200,
  }) async {
    _check();
    final left = pullsBeforeOffline;
    if (left != null) {
      if (left <= 0) {
        offline = true;
        throw const SyncOffline('fake connection dropped');
      }
      pullsBeforeOffline = left - 1;
    }
    pulls++;
    _pullsByCollection.update(collection, (n) => n + 1, ifAbsent: () => 1);
    return server._pull(collection, after, limit);
  }

  @override
  Stream<String> changes(List<String> collections) =>
      server._changes.stream.where(collections.contains);

  @override
  Future<ServerRecord> uploadFile(FileUpload file) async {
    _check();
    final record = server.collection(file.collection)[file.recordId];
    if (record == null) throw StateError('no record ${file.recordId}');
    final stored = 'stored_${file.fileName}';
    server.files['${file.collection}/${file.recordId}/${file.field}'] = (
      stored,
      file.bytes,
    );
    return Map.of(server.put(file.collection, {...record, file.field: stored}));
  }

  @override
  Future<Uint8List> downloadFile(
    String collection,
    String recordId,
    String fileName,
  ) async {
    _check();
    for (final MapEntry(:key, :value) in server.files.entries) {
      if (key.startsWith('$collection/$recordId/') && value.$1 == fileName) {
        return value.$2;
      }
    }
    throw StateError('no file $fileName');
  }

  @override
  Future<bool> hasAnyData(List<String> collections) async {
    _check();
    return collections.any((c) => server.live(c).isNotEmpty);
  }

  @override
  Future<void> close() async => closed = true;
}

/// A [WriteContext] with a fixed owner.
class TestWriteContext implements WriteContext {
  TestWriteContext({this.ownerId = 'user00000000001', this.tracksChanges = true});

  @override
  String ownerId;

  @override
  bool tracksChanges;

  int changes = 0;

  @override
  void localChanged() => changes++;
}

/// A clock that moves one millisecond every time it is read, from [start].
class TestClock {
  TestClock([DateTime? start]) : _now = start ?? DateTime.utc(2026, 12, 4, 9);

  DateTime _now;

  DateTime call() => _now = _now.add(const Duration(milliseconds: 1));

  /// Moves the clock on.
  void advance(Duration by) => _now = _now.add(by);
}
