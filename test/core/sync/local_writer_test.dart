import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';

import '../../helpers/fake_sync_backend.dart';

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
}
