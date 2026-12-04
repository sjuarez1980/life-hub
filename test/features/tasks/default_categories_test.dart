import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/core/sync/connect_controller.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';
import 'package:life_hub/core/sync/sync_service.dart';
import 'package:life_hub/features/tasks/data/default_categories.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/transaction_counter.dart';

const account = 'account00000001';
const profile = 'testprofile0001';

/// A device signed in to [account] on [server] (or device-only).
class Device {
  Device(
    FakeSyncServer server, {
    this.owner = account,
    this.online = true,
    TestClock? clock,
  }) : db = memoryDatabase() {
    backend = FakeSyncBackend(server);
    writer = LocalWriter(
      db,
      TestWriteContext(ownerId: owner, tracksChanges: online),
      clock: (clock ?? TestClock()).call,
    );
    service = SyncService(db: db, backend: backend, log: (_) {});
  }

  final String owner;
  final bool online;
  final AppDatabase db;
  late final FakeSyncBackend backend;
  late final LocalWriter writer;
  late final SyncService service;

  /// What SyncController does: sync, then run the setup.
  Future<void> open() async {
    if (online) await service.sync();
    await const DefaultCategories().plannerReady(
      PlannerReady(db: db, writer: writer, ownerId: owner, server: online),
    );
  }

  Future<List<CategoryRecord>> categories() =>
      (db.select(db.categories)
            ..where((c) => c.deleted.equals(false))
            ..orderBy([(c) => OrderingTerm.asc(c.sort)]))
          .get();
}

void main() {
  setUpAll(registerPocketBaseFallbacks);

  late FakeSyncServer server;
  final devices = <Device>[];

  Device device({String owner = account, bool online = true, TestClock? clock}) {
    final d = Device(server, owner: owner, online: online, clock: clock);
    devices.add(d);
    return d;
  }

  setUp(() => server = FakeSyncServer());

  tearDown(() async {
    for (final d in devices) {
      await d.db.close();
    }
    devices.clear();
  });

  String idOf(PlannerCategory c, [String owner = account]) =>
      DefaultCategories.idFor(owner, c);

  test('a new planner gets the ten defaults, each with its theme color', () async {
    final d = device(owner: profile, online: false);
    await d.open();

    final rows = await d.categories();
    expect(rows.map((c) => c.name), [
      'Work', 'Family', 'Appointments', 'Sports', 'Personal',
      'School', 'Holidays', 'Health', 'Finance', 'Home',
    ]);
    expect(rows.map((c) => c.color), [for (final c in PlannerCategory.values) c.name]);
    expect(rows.map((c) => c.sort), List.generate(10, (i) => i));
    expect(rows.every((c) => c.owner == profile), isTrue);
    expect(rows.first.id, idOf(PlannerCategory.work, profile));
    expect(rows.first.icon, 'work');
    expect(rows.first.section, 'work');
    expect(rows.every((c) => c.clientUpdated == generatedRecordTime), isTrue);
  });

  test('seeding is one database transaction, with nothing nested', () async {
    final counter = TransactionCounter();
    final db = AppDatabase(NativeDatabase.memory().interceptWith(counter));
    addTearDown(db.close);
    await const DefaultCategories().plannerReady(
      PlannerReady(
        db: db,
        writer: LocalWriter(db, TestWriteContext(ownerId: profile, tracksChanges: false)),
        ownerId: profile,
        server: false,
      ),
    );
    expect(await db.categories.count().getSingle(), 10);
    expect(counter.begun, 1);
  });

  test('running again adds nothing, and deleted defaults stay deleted', () async {
    final d = device(owner: profile, online: false);
    await d.open();
    await d.open();
    expect(await d.categories(), hasLength(10));

    await d.writer.delete(d.db.categories, idOf(PlannerCategory.sports, profile));
    await d.open();
    expect(await d.categories(), hasLength(9));

    for (final c in await d.categories()) {
      await d.writer.delete(d.db.categories, c.id);
    }
    await d.open();
    expect(await d.categories(), isEmpty);
  });

  test('a new account gets them once, and they reach the server', () async {
    final d = device();
    await d.open();
    await d.service.sync();

    expect(server.live('categories'), hasLength(10));
    expect(
      server.live('categories').map((r) => r['id']),
      containsAll([for (final c in PlannerCategory.values) idOf(c)]),
    );
    expect(await d.db.outbox.count().getSingle(), 0);
  });

  test('an account that already has categories gets no defaults', () async {
    server.put('categories', _serverCategory('mycategory00001', 'Side hustle'));
    final d = device();
    await d.open();
    expect((await d.categories()).map((c) => c.name), ['Side hustle']);
  });

  test('an account whose categories were all deleted gets none back', () async {
    server.put('categories', {
      ..._serverCategory(idOf(PlannerCategory.work), 'Work'),
      'deleted': true,
    });
    final d = device();
    await d.open();
    await d.service.sync();
    expect(await d.categories(), isEmpty);
    expect(server.live('categories'), isEmpty);
  });

  test('two devices setting up one new account offline make one set', () async {
    final phone = device();
    final tablet = device();
    // Both open the empty account before either has sent anything.
    await phone.open();
    await tablet.open();
    await phone.service.sync();
    await tablet.service.sync();
    await phone.service.sync();

    expect(server.live('categories'), hasLength(10));
    for (final d in [phone, tablet]) {
      expect(await d.categories(), hasLength(10));
      expect(await d.db.outbox.count().getSingle(), 0);
    }
  });

  test("a late copy from another device doesn't undo a rename", () async {
    final phone = device();
    // The tablet sets up an hour after the rename, without having synced.
    final tablet = device(clock: TestClock(DateTime.utc(2026, 12, 4, 10)));
    await phone.open();
    await tablet.open(); // seeded too, but not sent yet
    await phone.service.sync();
    await phone.writer.update(
      phone.db.categories,
      idOf(PlannerCategory.work),
      const CategoriesCompanion(name: Value('Office')),
    );
    await phone.service.sync();

    await tablet.service.sync();

    expect(server.collection('categories')[idOf(PlannerCategory.work)]!['name'], 'Office');
    expect((await tablet.categories()).first.name, 'Office');
  });

  test('the app runs it for a device-only planner when it opens', () async {
    final auth = await deviceOnlyAuth();
    addTearDown(auth.dispose);
    final sync = testSyncController(auth);
    await sync.syncNow();
    final rows = await sync.database.select(sync.database.categories).get();
    expect(rows, hasLength(10));
  });

  test('moving a device-only planner into an account that has its own defaults: one set, tasks follow',
      () async {
    // The account was set up on another device already.
    final other = device();
    await other.open();
    await other.service.sync();
    expect(server.live('categories'), hasLength(10));

    // This phone was used on its own, with a task in Work.
    final db = memoryDatabase();
    addTearDown(db.close);
    final prefs = InMemoryAuthPrefs(mode: AppMode.deviceOnly, deviceProfileId: profile);
    final pb = FakeServer()..acceptSignIn(testUser(id: account));
    final auth = fakeAuth(
      server: pb,
      prefs: prefs,
      sessions: InMemorySessionStorage(),
      localData: db,
    );
    addTearDown(auth.dispose);
    await auth.init();
    final writer = LocalWriter(db, TestWriteContext(ownerId: profile, tracksChanges: false));
    await const DefaultCategories().plannerReady(
      PlannerReady(db: db, writer: writer, ownerId: profile, server: false),
    );
    final taskId = await writer.insert(
      db.tasks,
      TasksCompanion(
        title: const Value('Finish report'),
        category: Value(idOf(PlannerCategory.work, profile)),
      ),
    );

    final connect = ConnectController(
      db: db,
      auth: auth,
      backendFor: (_) => FakeSyncBackend(server),
      setups: const [DefaultCategories()],
      log: (_) {},
    );
    addTearDown(connect.dispose);
    await connect.signIn(serverUrl: testServer, email: 'a@b.co', password: 'pw');
    expect(connect.step, ConnectStep.askMerge);
    await connect.merge();
    expect(connect.step, ConnectStep.done);

    expect(server.live('categories'), hasLength(10), reason: 'not two of each');
    expect(server.collection('tasks')[taskId]!['category'], idOf(PlannerCategory.work));
    final local = await (db.select(db.categories)).get();
    expect(local.map((c) => c.id).toSet(), {for (final c in PlannerCategory.values) idOf(c)});
  });
}

Map<String, dynamic> _serverCategory(String id, String name) => {
  'id': id,
  'owner': account,
  'deleted': false,
  'client_updated': '2026-12-01 09:00:00.000Z',
  'name': name,
  'color': 'work',
  'icon': '',
  'section': '',
  'sort': 0,
};
