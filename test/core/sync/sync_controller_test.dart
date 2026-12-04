import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/network_signal.dart';
import 'package:life_hub/core/sync/sync_backend.dart';
import 'package:life_hub/core/sync/sync_controller.dart';
import 'package:life_hub/core/sync/sync_status.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';

class _Network implements NetworkSignal {
  // Closed in tearDown.
  // ignore: close_sinks
  final controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get onlineChanges => controller.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerPocketBaseFallbacks);

  late AppDatabase db;
  late FakeServer pbServer;
  late AuthController auth;
  late FakeSyncServer syncServer;
  late List<FakeSyncBackend> backends;
  late _Network network;
  late SyncController sync;

  const debounce = Duration(milliseconds: 40);
  const interval = Duration(milliseconds: 300);

  SyncController controller({bool lifecycle = false}) => SyncController(
    db: db,
    auth: auth,
    backendFor: (state, auth) {
      final fallback = defaultBackendFor(state, auth);
      if (fallback is NoSyncBackend || fallback == null) return fallback;
      final backend = FakeSyncBackend(syncServer);
      backends.add(backend);
      return backend;
    },
    network: network,
    debounce: debounce,
    interval: interval,
    liveDelay: const Duration(milliseconds: 5),
    watchLifecycle: lifecycle,
    log: (_) {},
  );

  Future<void> signIn() async {
    pbServer.acceptSignIn(testUser());
    await auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'pw');
  }

  Future<void> settle([Duration extra = Duration.zero]) async {
    await Future<void>.delayed(const Duration(milliseconds: 20) + extra);
    await sync.service?.sync();
  }

  Future<void> addProbe(String title) => sync.writer.insert(
    db.syncProbe,
    SyncProbeCompanion(title: Value(title)),
  );

  setUp(() async {
    db = memoryDatabase();
    pbServer = FakeServer();
    auth = fakeAuth(server: pbServer, localData: db);
    await auth.init();
    syncServer = FakeSyncServer();
    backends = [];
    network = _Network();
  });

  tearDown(() async {
    sync.dispose();
    auth.dispose();
    await network.controller.close();
    await db.close();
  });

  test('device-only: no backend, nothing queued, status says so', () async {
    await auth.chooseDeviceOnly();
    sync = controller();
    await settle();

    expect(sync.status, SyncStatus.deviceOnly);
    expect(sync.tracksChanges, isFalse);
    await addProbe('Local');
    expect(await db.outbox.count().getSingle(), 0);
    expect(backends, isEmpty);
    final row = await db.select(db.syncProbe).getSingle();
    expect(row.owner, (auth.state.ownerId));
  });

  test('no planner open: writes are refused and status is idle', () async {
    sync = controller();
    expect(sync.status, SyncStatus.idle);
    expect(() => addProbe('x'), throwsStateError);
  });

  test('signing in starts a sync with the server backend', () async {
    sync = controller();
    await signIn();
    await settle();

    expect(backends, hasLength(1));
    expect(backends.single.pulls, greaterThanOrEqualTo(1));
    expect(sync.status.phase, SyncPhase.synced);
  });

  test('local writes sync once, after a quiet pause', () async {
    sync = controller();
    await signIn();
    await settle();
    final pullsBefore = backends.single.pulls;

    await addProbe('A');
    await addProbe('B');
    await addProbe('C');
    await Future<void>.delayed(debounce ~/ 2);
    expect(backends.single.pushes, 0, reason: 'still waiting for the pause');

    await settle(debounce);
    expect(backends.single.pushes, 3);
    expect(syncServer.live('sync_probe'), hasLength(3));
    expect(backends.single.pulls, greaterThan(pullsBefore));
  });

  test('coming back online syncs', () async {
    sync = controller();
    await signIn();
    await settle();
    final backend = backends.single;
    backend.offline = true;
    await addProbe('Offline');
    await settle(debounce);
    expect(sync.status.phase, SyncPhase.offline);

    backend.offline = false;
    network.controller.add(true);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await sync.service!.sync();
    expect(syncServer.live('sync_probe'), hasLength(1));
    expect(sync.status.phase, SyncPhase.synced);
  });

  test('a change on the server is pulled straight away', () async {
    sync = controller();
    await signIn();
    await settle();

    syncServer.put('sync_probe', {
      'id': 'fromotherdevice',
      'owner': 'user00000000001',
      'deleted': false,
      'client_updated': '2026-12-04 09:00:00.000Z',
      'title': 'From elsewhere',
      'attachment': '',
    });
    await Future<void>.delayed(const Duration(milliseconds: 60));

    final rows = await db.select(db.syncProbe).get();
    expect(rows.single.title, 'From elsewhere');
  });

  test('syncs every interval while in the foreground', () async {
    sync = controller();
    await signIn();
    await settle();
    final pullsBefore = backends.single.pulls;

    await Future<void>.delayed(interval * 2 + const Duration(milliseconds: 80));
    expect(backends.single.pulls - pullsBefore, greaterThanOrEqualTo(2));
  });

  test('coming back to the foreground syncs; hidden stops the timer', () async {
    final binding = WidgetsBinding.instance;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    sync = controller(lifecycle: true);
    await signIn();
    await settle();

    binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    final pullsHidden = backends.single.pulls;
    await Future<void>.delayed(interval + const Duration(milliseconds: 80));
    expect(backends.single.pulls, pullsHidden, reason: 'no timer while hidden');

    binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(backends.single.pulls, greaterThan(pullsHidden));
  });

  test('signing out closes the backend and stops syncing', () async {
    sync = controller();
    await signIn();
    await settle();

    await auth.signOut();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(backends.single.closed, isTrue);
    expect(sync.status, SyncStatus.idle);
    expect(sync.service, isNull);
  });
}
