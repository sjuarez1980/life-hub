import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/features/settings/connect_server_page.dart';
import 'package:life_hub/features/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  late AppDatabase db;
  late FakeServer pb;
  late InMemoryAuthPrefs prefs;
  late FakeSyncServer syncServer;
  late AuthController auth;
  final user = testUser(id: 'account00000001');

  // Built inside each test (not in setUp), so its futures run on the
  // widget test's clock.
  Future<void> arrange() async {
    db = memoryDatabase();
    addTearDown(db.close);
    pb = FakeServer()..acceptSignIn(user);
    prefs = InMemoryAuthPrefs();
    syncServer = FakeSyncServer();
    auth = fakeAuth(server: pb, prefs: prefs, localData: db);
    await auth.init();
    await auth.chooseDeviceOnly();
    final writer = LocalWriter(
      db,
      TestWriteContext(ownerId: auth.state.ownerId!, tracksChanges: false),
    );
    for (var i = 0; i < 3; i++) {
      await writer.insert(
        db.syncProbe,
        SyncProbeCompanion(title: Value('Local $i')),
      );
    }
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(field('Server address'), testServer);
    await tester.enterText(field('Email'), 'a@b.co');
    await tester.enterText(field('Password'), 'password1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in and connect'));
    await tester.pumpAndSettle();
  }

  for (final width in [TestWidths.compact, TestWidths.medium, 1920.0]) {
    testWidgets(
      'an empty account: uploads, says so and goes back to Settings at ${width}dp',
      (tester) async {
        await arrange();
        await pumpApp(
          tester,
          width: width,
          auth: auth,
          database: db,
          syncServer: syncServer,
          location: '/settings/connect',
        );
        expect(find.text(ConnectServerPage.intro), findsOneWidget);

        await signIn(tester);

        expect(auth.state, isA<SignedIn>());
        expect(prefs.mode, AppMode.server);
        expect(syncServer.live('sync_probe'), hasLength(3));
        expect(find.text(ConnectServerPage.doneMessage), findsWidgets);
        expect(currentPath(tester), '/settings');
        expect(find.byType(SettingsPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'the account has data: asks, and cancel keeps the phone as it was',
    (tester) async {
      await arrange();
      syncServer.put('sync_probe', {
        'id': 'serverrecord001',
        'owner': user.id,
        'deleted': false,
        'client_updated': '2026-12-01 09:00:00.000Z',
        'title': 'On server',
        'attachment': '',
      });
      await pumpApp(
        tester,
        auth: auth,
        database: db,
        syncServer: syncServer,
        location: '/settings/connect',
      );
      await signIn(tester);
      expect(find.text(ConnectServerPage.mergeQuestion), findsOneWidget);

      await tester.tap(find.text(ConnectServerPage.keepLabel));
      await tester.pumpAndSettle();
      expect(find.text(ConnectServerPage.intro), findsOneWidget);
      expect(auth.state, isA<DeviceOnly>());
      expect(syncServer.live('sync_probe'), hasLength(1));
    },
  );

  testWidgets('the account has data: merge brings both together', (
    tester,
  ) async {
    await arrange();
    syncServer.put('sync_probe', {
      'id': 'serverrecord001',
      'owner': user.id,
      'deleted': false,
      'client_updated': '2026-12-01 09:00:00.000Z',
      'title': 'On server',
      'attachment': '',
    });
    await pumpApp(
      tester,
      auth: auth,
      database: db,
      syncServer: syncServer,
      location: '/settings/connect',
    );
    await signIn(tester);
    await tester.tap(
      find.widgetWithText(FilledButton, ConnectServerPage.mergeLabel),
    );
    await tester.pumpAndSettle();
    expect(syncServer.live('sync_probe'), hasLength(4));
    expect(auth.state, isA<SignedIn>());
  });

  testWidgets(
    'a dropped connection pauses; the app stays here until it continues',
    (tester) async {
      await arrange();
      var made = 0;
      await pumpApp(
        tester,
        auth: auth,
        database: db,
        syncServer: syncServer,
        location: '/settings/connect',
        // The first backend checks the account; the second drops mid-upload.
        connectBackendFor: (_) {
          final backend = FakeSyncBackend(syncServer);
          if (made++ == 1) backend.pushesBeforeOffline = 1;
          return backend;
        },
      );
      await signIn(tester);

      expect(find.text(ConnectServerPage.resumeLabel), findsOneWidget);
      expect(syncServer.live('sync_probe'), hasLength(1));

      // Back does nothing, and other pages lead back here.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/settings/connect');
      routerOf(tester).go('/');
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/settings/connect');

      await tester.tap(
        find.widgetWithText(FilledButton, ConnectServerPage.resumeLabel),
      );
      await tester.pumpAndSettle();
      expect(syncServer.live('sync_probe'), hasLength(3));
      expect(syncServer.creates.where((c) => c.$1 == 'sync_probe'), hasLength(3));
      // The default categories this planner started with moved too.
      expect(syncServer.live('categories'), hasLength(10));
      expect(
        syncServer.creates.toSet(),
        hasLength(syncServer.creates.length),
        reason: 'nothing created twice',
      );
      expect(currentPath(tester), '/settings');
    },
  );
}
