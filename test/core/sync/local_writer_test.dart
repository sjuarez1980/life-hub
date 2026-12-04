import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/transaction_counter.dart';

void main() {
  late AppDatabase db;
  late TestWriteContext context;
  late TestClock clock;
  late LocalWriter writer;

  setUp(() {
    db = memoryDatabase();
    context = TestWriteContext();
    clock = TestClock();
    writer = LocalWriter(db, context, clock: clock.call);
  });

  tearDown(() => db.close());

  Future<List<OutboxEntry>> outbox() =>
      (db.select(db.outbox)..orderBy([(o) => OrderingTerm.asc(o.seq)])).get();

  Future<SyncProbeRecord?> probe(String id) =>
      (db.select(db.syncProbe)..where((p) => p.id.equals(id))).getSingleOrNull();

  SyncProbeCompanion titled(String title) => SyncProbeCompanion(title: Value(title));

  test('insert saves the record with the base columns and queues it', () async {
    final id = await writer.insert(db.syncProbe, titled('First'));

    expect(isValidId(id), isTrue);
    final row = (await probe(id))!;
    expect(row.title, 'First');
    expect(row.owner, 'user00000000001');
    expect(row.deleted, isFalse);
    expect(row.clientUpdated.isUtc, isTrue);
    expect(row.clientUpdated.microsecond, 0, reason: 'whole milliseconds');
    expect(row.serverUpdated, isNull);
    expect(row.syncState, SyncState.pending);
    expect((await outbox()).map((e) => (e.collection, e.recordId)), [
      ('sync_probe', id),
    ]);
    expect(context.changes, 1);
  });

  test('the record and its outbox entry are saved together or not at all', () async {
    // Make every outbox insert fail after the record has been written.
    await db.customStatement(
      'CREATE TRIGGER fail_outbox BEFORE INSERT ON outbox '
      "BEGIN SELECT RAISE(ABORT, 'outbox unavailable'); END",
    );

    await expectLater(writer.insert(db.syncProbe, titled('Lost')), throwsA(anything));

    expect(await db.select(db.syncProbe).get(), isEmpty);
    expect(await outbox(), isEmpty);
    expect(context.changes, 0);
  });

  test('several edits to one record make one outbox entry that keeps its place', () async {
    final a = await writer.insert(db.syncProbe, titled('A'));
    final b = await writer.insert(db.syncProbe, titled('B'));
    final firstSeq = (await outbox()).first.seq;

    await writer.update(db.syncProbe, a, titled('A2'));
    await writer.update(db.syncProbe, a, titled('A3'));

    final entries = await outbox();
    expect(entries.map((e) => e.recordId), [a, b]);
    expect(entries.first.seq, firstSeq);
    expect((await probe(a))!.title, 'A3');
  });

  test('editing a refused record queues it for another try', () async {
    final id = await writer.insert(db.syncProbe, titled('A'));
    await (db.update(db.outbox)).write(
      const OutboxCompanion(attempts: Value(3), lastError: Value('refused')),
    );

    await writer.update(db.syncProbe, id, titled('Fixed'));

    final entry = (await outbox()).single;
    expect(entry.lastError, isNull);
    expect(entry.attempts, 0);
  });

  test('update keeps the id and owner and moves the edit time forward', () async {
    final id = await writer.insert(db.syncProbe, titled('A'));
    final before = (await probe(id))!;

    await writer.update(
      db.syncProbe,
      id,
      const SyncProbeCompanion(
        title: Value('B'),
        owner: Value('someone0000else'),
        id: Value('different000000'),
      ),
    );

    final after = (await probe(id))!;
    expect(after.owner, before.owner);
    expect(after.title, 'B');
    expect(after.clientUpdated.isAfter(before.clientUpdated), isTrue);
  });

  test('updating a missing or deleted record fails', () async {
    expect(
      () => writer.update(db.syncProbe, newLocalId(), titled('x')),
      throwsStateError,
    );
    final id = await writer.insert(db.syncProbe, titled('A'));
    await writer.delete(db.syncProbe, id);
    expect(() => writer.update(db.syncProbe, id, titled('x')), throwsStateError);
  });

  test('with a server, delete marks the record deleted and queues it', () async {
    final id = await writer.insert(db.syncProbe, titled('A'));
    await writer.delete(db.syncProbe, id);

    final row = (await probe(id))!;
    expect(row.deleted, isTrue);
    expect(row.syncState, SyncState.pending);
    expect((await outbox()).single.recordId, id);
  });

  test('device-only: nothing is queued and delete removes the record', () async {
    context.tracksChanges = false;
    final id = await writer.insert(db.syncProbe, titled('A'));
    await writer.update(db.syncProbe, id, titled('B'));

    expect((await probe(id))!.syncState, SyncState.synced);
    expect(await outbox(), isEmpty);

    await writer.delete(db.syncProbe, id);
    expect(await probe(id), isNull);
    expect(await outbox(), isEmpty);
    expect(await db.unsyncedChangeCount(), 0);
  });

  test('a new file for a field replaces the one still waiting', () async {
    final id = await writer.insert(db.syncProbe, titled('A'));
    await writer.attachFile(
      db.syncProbe,
      id,
      field: 'attachment',
      fileName: 'one.txt',
      bytes: Uint8List.fromList([1]),
    );
    await writer.attachFile(
      db.syncProbe,
      id,
      field: 'attachment',
      fileName: 'two.txt',
      bytes: Uint8List.fromList([2]),
    );

    final files = await db.select(db.pendingFiles).get();
    expect(files.single.fileName, 'two.txt');
    expect(files.single.bytes, [2]);
    expect((await probe(id))!.attachment, 'two.txt');
    expect(await db.unsyncedChangeCount(), 2, reason: 'one record, one file');

    await writer.delete(db.syncProbe, id);
    expect(await db.select(db.pendingFiles).get(), isEmpty);
  });

  test('clearAll empties every table', () async {
    await writer.insert(db.syncProbe, titled('A'));
    await db.writeMeta('k', 'v');
    await db.clearAll();
    for (final table in db.allTables) {
      expect(await db.select(table).get(), isEmpty, reason: table.actualTableName);
    }
  });

  test('ids given by the caller must be valid', () {
    expect(
      () => writer.insert(db.syncProbe, titled('A'), id: 'Not-An-Id'),
      throwsArgumentError,
    );
  });

  group('put (a record with a known id)', () {
    const id = 'probeaaaaaaaaa1';

    test('adds the record when it is new, and queues it', () async {
      await writer.put(db.syncProbe, id, titled('New'));
      expect((await probe(id))!.title, 'New');
      expect((await outbox()).map((o) => o.recordId), [id]);
      expect(writer.ownerId, 'user00000000001');
    });

    test('brings back a deleted record with the new values', () async {
      await writer.insert(db.syncProbe, titled('Old'), id: id);
      await writer.delete(db.syncProbe, id);
      await writer.put(db.syncProbe, id, titled('Back'));
      final row = (await probe(id))!;
      expect((row.title, row.deleted), ('Back', false));
      expect(await outbox(), hasLength(1));
    });

    test('keeps what the server last confirmed', () async {
      await writer.insert(db.syncProbe, titled('Old'), id: id);
      await db.customStatement(
        "UPDATE sync_probe SET server_updated = '2026-12-04T09:00:00.000Z' WHERE id = '$id'",
      );
      final confirmed = (await probe(id))!.serverUpdated;
      await writer.put(db.syncProbe, id, titled('Replaced'));
      expect((await probe(id))!.serverUpdated, confirmed);
      expect(confirmed, isNotNull);
    });

    test('refuses an invalid id', () {
      expect(() => writer.put(db.syncProbe, 'bad', titled('x')), throwsArgumentError);
    });
  });

  group('transaction', () {
    test('changes inside it are saved together or not at all', () async {
      await expectLater(
        writer.transaction(() async {
          await writer.insert(db.syncProbe, titled('One'));
          await writer.insert(db.syncProbe, titled('Two'));
          throw StateError('changed my mind');
        }),
        throwsStateError,
      );
      expect(await db.select(db.syncProbe).get(), isEmpty);
      expect(await outbox(), isEmpty);

      await writer.transaction(() async {
        await writer.insert(db.syncProbe, titled('One'));
        await writer.insert(db.syncProbe, titled('Two'));
      });
      expect(await db.select(db.syncProbe).get(), hasLength(2));
      expect(await outbox(), hasLength(2));
    });

    test('opens one database transaction, never nested ones (the web needs this)',
        () async {
      final counter = TransactionCounter();
      final counted = AppDatabase(NativeDatabase.memory().interceptWith(counter));
      addTearDown(counted.close);
      final w = LocalWriter(counted, TestWriteContext(), clock: clock.call);

      await w.transaction(() async {
        final id = await w.insert(counted.syncProbe, titled('A'));
        await w.update(counted.syncProbe, id, titled('B'));
        await w.transaction(() => w.insert(counted.syncProbe, titled('C')));
        await w.delete(counted.syncProbe, id);
      });

      expect(counter.begun, 1);
    });
  });

  group('telling the app about changes', () {
    test('inside a transaction: once, after it is saved, outside it', () async {
      // Like SyncController: localChanged starts a timer that later reads
      // the database. A timer started inside the transaction would run its
      // reads in the closed transaction.
      final reads = <Future<int>>[];
      final ctx = _CallbackContext(
        () => reads.add(Future(() => db.syncProbe.count().getSingle())),
      );
      final w = LocalWriter(db, ctx, clock: clock.call);

      await w.transaction(() async {
        final id = await w.insert(db.syncProbe, titled('A'));
        await w.update(db.syncProbe, id, titled('B'));
        expect(ctx.calls, 0, reason: 'not while the transaction is open');
      });

      expect(ctx.calls, 1);
      expect(await Future.wait(reads), [1]);
    });

    test('a transaction that fails tells nothing', () async {
      final ctx = _CallbackContext(() {});
      final w = LocalWriter(db, ctx, clock: clock.call);
      await expectLater(
        w.transaction(() async {
          await w.insert(db.syncProbe, titled('A'));
          throw StateError('no');
        }),
        throwsStateError,
      );
      expect(ctx.calls, 0);
    });

    test('a single change outside a transaction tells at once', () async {
      final ctx = _CallbackContext(() {});
      final w = LocalWriter(db, ctx, clock: clock.call);
      await w.insert(db.syncProbe, titled('A'));
      expect(ctx.calls, 1);
    });
  });
}

class _CallbackContext implements WriteContext {
  _CallbackContext(this._onChanged);

  final void Function() _onChanged;
  int calls = 0;

  @override
  String get ownerId => 'user00000000001';

  @override
  bool get tracksChanges => true;

  @override
  void localChanged() {
    calls++;
    _onChanged();
  }
}
