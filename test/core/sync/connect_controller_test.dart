import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/connect_controller.dart';
import 'package:life_hub/core/sync/local_writer.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  late AppDatabase db;
  late FakeServer pb;
  late InMemoryAuthPrefs prefs;
  late InMemorySessionStorage sessions;
  late FakeSyncServer syncServer;
  late List<FakeSyncBackend> backends;
  late AuthController auth;
  late ConnectController connect;
  final user = testUser(id: 'account00000001');

  AuthController newAuth() =>
      fakeAuth(server: pb, prefs: prefs, sessions: sessions, localData: db);

  ConnectController newConnect(AuthController auth) => ConnectController(
    db: db,
    auth: auth,
    backendFor: (_) {
      final backend = FakeSyncBackend(syncServer);
      backends.add(backend);
      return backend;
    },
    pageSize: 50,
    log: (_) {},
  );

  Future<void> addLocal(int count) async {
    final writer = LocalWriter(
      db,
      TestWriteContext(ownerId: auth.state.ownerId!, tracksChanges: false),
    );
    for (var i = 0; i < count; i++) {
      await writer.insert(db.syncProbe, SyncProbeCompanion(title: Value('Local $i')));
    }
  }

  Future<void> signIn() =>
      connect.signIn(serverUrl: testServer, email: 'a@b.co', password: 'pw');

  setUp(() async {
    db = memoryDatabase();
    pb = FakeServer()..acceptSignIn(user);
    prefs = InMemoryAuthPrefs();
    sessions = InMemorySessionStorage();
    syncServer = FakeSyncServer();
    backends = [];
    auth = newAuth();
    await auth.init();
    await auth.chooseDeviceOnly();
    connect = newConnect(auth);
    await connect.init();
  });

  tearDown(() async {
    connect.dispose();
    auth.dispose();
    await db.close();
  });

  test('an empty account: everything uploads, then the app switches to the server', () async {
    final profile = auth.state.ownerId!;
    await addLocal(30);

    await signIn();

    expect(connect.step, ConnectStep.done);
    expect(auth.state, isA<SignedIn>());
    expect(prefs.mode, AppMode.server);
    expect(syncServer.live('sync_probe'), hasLength(30));
    expect(syncServer.creates, hasLength(30));
    final rows = await db.select(db.syncProbe).get();
    expect(rows.every((r) => r.owner == user.id), isTrue);
    expect(rows.any((r) => r.owner == profile), isFalse);
    expect(rows.every((r) => r.syncState == SyncState.synced), isTrue);
    expect(await db.outbox.count().getSingle(), 0);
    expect(await db.readMeta(ConnectController.stageKey), isNull);
    expect(connect.inProgress, isFalse);
  });

  test('the account already has data: cancel leaves the phone as it was', () async {
    syncServer.put('sync_probe', _serverRecord('serverrecord001', 'On server'));
    await addLocal(3);

    await signIn();
    expect(connect.step, ConnectStep.askMerge);

    await connect.cancel();
    expect(connect.step, ConnectStep.signIn);
    expect(auth.state, isA<DeviceOnly>());
    expect(auth.connectingAccount, isNull);
    expect(await sessions.read(), isNull);
    final rows = await db.select(db.syncProbe).get();
    expect(rows.every((r) => r.owner == auth.state.ownerId), isTrue);
    expect(await db.outbox.count().getSingle(), 0);
    expect(syncServer.live('sync_probe'), hasLength(1));
  });

  test('the account already has data: merge brings both together', () async {
    syncServer.put('sync_probe', _serverRecord('serverrecord001', 'On server'));
    await addLocal(3);

    await signIn();
    await connect.merge();

    expect(connect.step, ConnectStep.done);
    expect(syncServer.live('sync_probe'), hasLength(4));
    final titles = (await db.select(db.syncProbe).get()).map((r) => r.title).toSet();
    expect(titles, {'On server', 'Local 0', 'Local 1', 'Local 2'});
  });

  test('a temporary password must be replaced first', () async {
    final temp = testUser(id: user.id, temporaryPassword: true);
    pb
      ..acceptSignIn(temp)
      ..acceptPasswordChange(temp);
    await addLocal(2);

    await signIn();
    expect(connect.step, ConnectStep.newPassword);
    expect(auth.state, isA<DeviceOnly>(), reason: 'nothing moved yet');

    await connect.setNewPassword('a-new-password');
    expect(connect.step, ConnectStep.done);
    expect(syncServer.live('sync_probe'), hasLength(2));
  });

  test('a dropped connection pauses; continuing sends only what is left', () async {
    await addLocal(40);
    syncServer.tick = const Duration(milliseconds: 1);
    // The first backend checks for data; the second uploads and drops.
    final original = connect;
    connect = ConnectController(
      db: db,
      auth: auth,
      backendFor: (_) {
        final backend = FakeSyncBackend(syncServer);
        if (backends.length == 1) backend.pushesBeforeOffline = 20;
        backends.add(backend);
        return backend;
      },
      log: (_) {},
    );
    original.dispose();

    await signIn();
    expect(connect.step, ConnectStep.paused);
    expect(connect.inProgress, isTrue);
    expect(connect.done, 20);
    expect(connect.total, 40);
    expect(syncServer.live('sync_probe'), hasLength(20));
    expect(AuthRoutes.redirect(auth.state, Uri.parse('/daily'), connecting: true),
        AuthRoutes.connectServer);

    await connect.resume();
    expect(connect.step, ConnectStep.done);
    expect(syncServer.live('sync_probe'), hasLength(40));
    expect(syncServer.creates, hasLength(40), reason: 'nothing created twice');
  });

  test('closing the app part way: the next launch carries on', () async {
    await addLocal(30);
    backends.clear();
    final original = connect;
    connect = ConnectController(
      db: db,
      auth: auth,
      backendFor: (_) {
        final backend = FakeSyncBackend(syncServer);
        if (backends.length == 1) backend.pushesBeforeOffline = 10;
        backends.add(backend);
        return backend;
      },
      log: (_) {},
    );
    original.dispose();
    await signIn();
    expect(connect.step, ConnectStep.paused);

    // "Restart": new controllers over the same storage and database.
    connect.dispose();
    auth.dispose();
    auth = newAuth();
    await auth.init();
    expect(auth.state, isA<DeviceOnly>());
    expect(auth.connectingAccount?.id, user.id);
    connect = newConnect(auth);
    await connect.init();
    expect(connect.step, ConnectStep.paused);
    expect(connect.inProgress, isTrue);

    await connect.resume();
    expect(connect.step, ConnectStep.done);
    expect(syncServer.live('sync_probe'), hasLength(30));
    expect(syncServer.creates, hasLength(30));
  });

  test('if the session was lost, signing in again as the same account resumes', () async {
    await addLocal(5);
    final original = connect;
    connect = ConnectController(
      db: db,
      auth: auth,
      backendFor: (_) {
        final backend = FakeSyncBackend(syncServer);
        if (backends.length == 1) backend.pushesBeforeOffline = 2;
        backends.add(backend);
        return backend;
      },
      log: (_) {},
    );
    original.dispose();
    await signIn();
    expect(connect.step, ConnectStep.paused);

    // Restart without the saved session.
    connect.dispose();
    auth.dispose();
    await sessions.clear();
    auth = newAuth();
    await auth.init();
    connect = newConnect(auth);
    await connect.init();
    expect(connect.step, ConnectStep.signIn);
    expect(connect.inProgress, isTrue, reason: 'still moving; the router keeps it here');
    expect(connect.message, contains(ConnectController.wrongAccountMessage));

    // Another account is refused...
    pb.acceptSignIn(testUser(id: 'someoneelse0001', email: 'other@b.co'));
    await expectLater(signIn(), throwsA(isA<AuthFailure>()));
    expect(auth.connectingAccount, isNull);

    // ...the right one carries on.
    pb.acceptSignIn(user);
    await signIn();
    expect(connect.step, ConnectStep.done);
    expect(syncServer.live('sync_probe'), hasLength(5));
    expect(syncServer.creates, hasLength(5));
  });

  test('starting the move is all or nothing', () async {
    final profile = auth.state.ownerId!;
    await addLocal(5);
    await db.customStatement(
      'CREATE TRIGGER fail_meta BEFORE INSERT ON sync_meta '
      "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
    );

    await expectLater(signIn(), throwsA(anything));

    final rows = await db.select(db.syncProbe).get();
    expect(rows.every((r) => r.owner == profile), isTrue);
    expect(await db.outbox.count().getSingle(), 0);
    expect(syncServer.live('sync_probe'), isEmpty);
  });

  test('offline while checking the account: back to the form, nothing moved', () async {
    await addLocal(2);
    final original = connect;
    connect = ConnectController(
      db: db,
      auth: auth,
      backendFor: (_) => FakeSyncBackend(syncServer)..offline = true,
      log: (_) {},
    );
    original.dispose();

    await signIn();
    expect(connect.step, ConnectStep.signIn);
    expect(connect.message, ConnectController.pausedMessage);
    expect(auth.connectingAccount, isNull);
    expect(await db.outbox.count().getSingle(), 0);
  });
}

Map<String, dynamic> _serverRecord(String id, String title) => {
  'id': id,
  'owner': 'account00000001',
  'deleted': false,
  'client_updated': '2026-12-01 09:00:00.000Z',
  'title': title,
  'attachment': '',
};
