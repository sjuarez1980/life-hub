import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/sync_backend.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/core/sync/sync_status.dart';

import '../../helpers/fake_sync_backend.dart';

/// One device: its own database, writer and sync service.
class Device {
  Device(FakeSyncServer server, {TestClock? clock, int pageSize = 200})
    : clock = clock ?? TestClock(),
      db = memoryDatabase() {
    backend = FakeSyncBackend(server);
    writer = LocalWriter(db, TestWriteContext(), clock: this.clock.call);
    service = SyncService(db: db, backend: backend, pageSize: pageSize, log: logs.add);
  }

  final TestClock clock;
  final AppDatabase db;
  late final FakeSyncBackend backend;
  late final LocalWriter writer;
  late final SyncService service;
  final logs = <String>[];

  Future<String> add(String title) =>
      writer.insert(db.syncProbe, SyncProbeCompanion(title: Value(title)));

  Future<void> rename(String id, String title) =>
      writer.update(db.syncProbe, id, SyncProbeCompanion(title: Value(title)));

  Future<void> remove(String id) => writer.delete(db.syncProbe, id);

  Future<List<SyncProbeRecord>> rows() =>
      (db.select(db.syncProbe)..orderBy([(p) => OrderingTerm.asc(p.id)])).get();

  Future<Map<String, String>> titles() async => {
    for (final row in await rows())
      if (!row.deleted) row.id: row.title,
  };

  Future<int> outboxSize() => db.outbox.count().getSingle();

  Future<void> close() => db.close();
}

void main() {
  late FakeSyncServer server;
  final devices = <Device>[];

  Device device({TestClock? clock, int pageSize = 200}) {
    final d = Device(server, clock: clock, pageSize: pageSize);
    devices.add(d);
    return d;
  }

  setUp(() => server = FakeSyncServer());

  tearDown(() async {
    for (final d in devices) {
      await d.close();
    }
    devices.clear();
  });

  group('push', () {
    test('sends the outbox oldest first, one request per record', () async {
      final d = device();
      final a = await d.add('A');
      final b = await d.add('B');
      await d.rename(a, 'A2');
      final c = await d.add('C');

      await d.service.sync();

      expect(server.accepted, [('sync_probe', a), ('sync_probe', b), ('sync_probe', c)]);
      expect(server.collection('sync_probe')[a]!['title'], 'A2');
      expect(await d.outboxSize(), 0);
      expect((await d.rows()).every((r) => r.syncState == SyncState.synced), isTrue);
      expect((await d.rows()).every((r) => r.serverUpdated != null), isTrue);
      expect(d.service.status.value, const SyncStatus(SyncPhase.synced));
    });

    test('a dropped connection stops the push; the next sync resumes without repeats', () async {
      final d = device();
      final ids = [for (var i = 0; i < 5; i++) await d.add('R$i')];
      d.backend.pushesBeforeOffline = 2;

      await d.service.sync();

      expect(d.service.status.value.phase, SyncPhase.offline);
      expect(d.service.status.value.pending, 3);
      expect(server.accepted.map((e) => e.$2), ids.take(2));

      d.backend
        ..offline = false
        ..pushesBeforeOffline = null;
      await d.service.sync();

      expect(server.accepted.map((e) => e.$2), ids);
      expect(server.creates, hasLength(5), reason: 'each record created once');
      expect(await d.outboxSize(), 0);
    });

    test('a deletion is sent as deleted=true, then removed locally', () async {
      final d = device();
      final id = await d.add('A');
      await d.service.sync();
      await d.remove(id);
      await d.service.sync();

      expect(server.collection('sync_probe')[id]!['deleted'], isTrue);
      expect(await d.rows(), isEmpty);
    });

    test('an edit made while a push is in flight is sent next', () async {
      final d = device();
      final id = await d.add('A');
      d.backend.afterServerAccepts = () => d.rename(id, 'B');

      await d.service.sync();

      expect(server.accepted.map((e) => e.$2), [id, id]);
      expect(server.collection('sync_probe')[id]!['title'], 'B');
      expect(await d.outboxSize(), 0);
      expect((await d.rows()).single.syncState, SyncState.synced);
    });

    test('a refused change is marked as an error and retried on request', () async {
      final d = device();
      final bad = await d.add('Bad');
      final good = await d.add('Good');
      d.backend.refuse[bad] = 'Title not allowed';

      await d.service.sync();

      expect(d.service.status.value.phase, SyncPhase.error);
      expect(d.service.status.value.message, "1 change couldn't be saved on the server.");
      final rows = {for (final r in await d.rows()) r.id: r};
      expect(rows[bad]!.syncState, SyncState.error);
      expect(rows[good]!.syncState, SyncState.synced);
      final entry = await d.db.select(d.db.outbox).getSingle();
      expect(entry.lastError, 'Title not allowed');

      // A normal sync doesn't resend it...
      final pushes = d.backend.pushes;
      await d.service.sync();
      expect(d.backend.pushes, pushes);

      // ...but "retry" does.
      d.backend.refuse.clear();
      await d.service.sync(retryFailed: true);
      expect(d.service.status.value.phase, SyncPhase.synced);
      expect(server.collection('sync_probe')[bad], isNotNull);
    });

    test('runs never overlap; a sync asked for during a run follows it once', () async {
      final d = device();
      await d.add('A');
      final first = d.service.sync();
      final second = d.service.sync();
      final third = d.service.sync();
      await Future.wait([first, second, third]);

      expect(server.creates, hasLength(1));
      expect(d.backend.pullsOf('sync_probe'), 2, reason: 'one run, then exactly one more');
    });

    test('device-only: the status says so and nothing is sent', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final service = SyncService(db: db, backend: const NoSyncBackend());
      await service.sync();
      expect(service.status.value, SyncStatus.deviceOnly);
    });
  });

  group('pull', () {
    test('pages through every record, even when many share one updated time', () async {
      server.tick = Duration.zero; // every record gets the same `updated`
      for (var i = 0; i < 450; i++) {
        server.put('sync_probe', _record('r${i.toString().padLeft(14, '0')}', 'T$i'));
      }
      final d = device(pageSize: 200);

      await d.service.sync();

      expect(await d.rows(), hasLength(450));
      expect(d.backend.pullsOf('sync_probe'), 3, reason: '200 + 200 + 50');
      final cursor = await d.service.readCursor('sync_probe');
      expect(cursor!.id, 'r00000000000449');
    });

    test('only records changed after the cursor are fetched next time', () async {
      final d = device();
      server.put('sync_probe', _record('a00000000000001', 'One'));
      await d.service.sync();
      server.put('sync_probe', _record('a00000000000002', 'Two'));

      final pullsBefore = d.backend.pullsOf('sync_probe');
      await d.service.sync();

      expect((await d.titles()).values, ['One', 'Two']);
      expect(d.backend.pullsOf('sync_probe') - pullsBefore, 1);
    });

    test('an interrupted pull resumes from the last saved page', () async {
      for (var i = 0; i < 25; i++) {
        server.put('sync_probe', _record('r${i.toString().padLeft(14, '0')}', 'T$i'));
      }
      final d = device(pageSize: 10);
      d.backend.pullsBeforeOffline = 1;

      await d.service.sync();
      expect(d.service.status.value.phase, SyncPhase.offline);
      expect(await d.rows(), hasLength(10));
      expect((await d.service.readCursor('sync_probe'))!.id, 'r00000000000009');

      d.backend
        ..offline = false
        ..pullsBeforeOffline = null;
      await d.service.sync();
      expect(await d.rows(), hasLength(25));
    });

    test('the cursor is kept per collection', () async {
      final d = device();
      server.put('sync_probe', _record('a00000000000001', 'One'));
      await d.service.sync();
      final rows = await d.db.select(d.db.syncCursors).get();
      expect(rows.map((r) => r.collection), ['sync_probe']);
    });

    test('a record deleted on the server is removed here', () async {
      final d = device();
      final id = await d.add('A');
      await d.service.sync();
      server.put('sync_probe', {
        ...server.collection('sync_probe')[id]!,
        'deleted': true,
        'client_updated': '2026-12-05 00:00:00.000Z',
      });

      await d.service.sync();
      expect(await d.rows(), isEmpty);
    });
  });

  group('conflicts: the newer edit wins', () {
    late Device one;
    late Device two;
    late String id;

    setUp(() async {
      final clock1 = TestClock();
      final clock2 = TestClock();
      one = device(clock: clock1);
      two = device(clock: clock2);
      id = await one.add('Original');
      await one.service.sync();
      await two.service.sync();
    });

    test('the older edit syncs first, then the newer one replaces it', () async {
      await one.rename(id, 'Older');
      two.clock.advance(const Duration(minutes: 5));
      await two.rename(id, 'Newer');

      await one.service.sync();
      await two.service.sync();
      await one.service.sync();

      expect((await one.titles())[id], 'Newer');
      expect((await two.titles())[id], 'Newer');
      expect(server.collection('sync_probe')[id]!['title'], 'Newer');
    });

    test('the newer edit syncs first; the older one is refused and dropped', () async {
      await one.rename(id, 'Older');
      two.clock.advance(const Duration(minutes: 5));
      await two.rename(id, 'Newer');

      await two.service.sync();
      await one.service.sync();

      expect((await one.titles())[id], 'Newer');
      expect((await one.rows()).single.syncState, SyncState.synced);
      expect(await one.outboxSize(), 0);
      expect(server.collection('sync_probe')[id]!['title'], 'Newer');
      expect(one.logs.any((l) => l.contains('conflict')), isTrue);
    });

    test('a pull keeps a newer local edit that is still waiting to be sent', () async {
      one.clock.advance(const Duration(minutes: 5));
      await one.rename(id, 'Local and newer');
      server.put('sync_probe', {
        ...server.collection('sync_probe')[id]!,
        'title': 'Server and older',
        'client_updated': '2026-12-04 09:01:00.000Z',
      });

      await one.service.pull('sync_probe');
      expect((await one.titles())[id], 'Local and newer');
      expect(await one.outboxSize(), 1);

      await one.service.sync();
      expect(server.collection('sync_probe')[id]!['title'], 'Local and newer');
    });

    test('a pull replaces an older local edit and drops it from the outbox', () async {
      await one.rename(id, 'Local and older');
      server.put('sync_probe', {
        ...server.collection('sync_probe')[id]!,
        'title': 'Server and newer',
        'client_updated': '2026-12-06 00:00:00.000Z',
      });

      await one.service.pull('sync_probe');
      expect((await one.titles())[id], 'Server and newer');
      expect(await one.outboxSize(), 0);
    });

    test('on a tie the server copy is kept', () async {
      await one.rename(id, 'Local');
      final local = (await one.rows()).single.clientUpdated;
      server.put('sync_probe', {
        ...server.collection('sync_probe')[id]!,
        'title': 'Server',
        'client_updated': local.toIso8601String(),
      });

      await one.service.pull('sync_probe');
      expect((await one.titles())[id], 'Server');
    });

    test('an offline delete loses to a newer edit made elsewhere', () async {
      await one.remove(id);
      two.clock.advance(const Duration(minutes: 5));
      await two.rename(id, 'Still wanted');
      await two.service.sync();
      await one.service.sync();

      expect((await one.titles())[id], 'Still wanted');
    });
  });

  group('files', () {
    test('a file uploads after its record and keeps the stored name', () async {
      final d = device();
      final id = await d.add('With file');
      await d.writer.attachFile(
        d.db.syncProbe,
        id,
        field: 'attachment',
        fileName: 'note.txt',
        bytes: Uint8List.fromList([1, 2, 3]),
      );

      await d.service.sync();

      expect(server.files['sync_probe/$id/attachment']!.$2, [1, 2, 3]);
      expect((await d.rows()).single.attachment, 'stored_note.txt');
      expect(await d.db.select(d.db.pendingFiles).get(), isEmpty);
      expect(await d.db.unsyncedChangeCount(), 0);

      final other = device();
      await other.service.sync();
      expect((await other.rows()).single.attachment, 'stored_note.txt');
      expect(
        await other.backend.downloadFile('sync_probe', id, 'stored_note.txt'),
        [1, 2, 3],
      );
    });
  });
}

ServerRecord _record(String id, String title) => {
  'id': id,
  'owner': 'user00000000001',
  'deleted': false,
  'client_updated': '2026-12-04 09:00:00.000Z',
  'title': title,
  'attachment': '',
};
