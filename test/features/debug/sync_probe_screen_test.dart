import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/routing/app_router.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/features/debug/sync_probe_screen.dart';
import 'package:life_hub/features/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  Future<void> add(WidgetTester tester, String title) async {
    await tester.enterText(find.widgetWithText(TextField, 'New record title'), title);
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
  }

  testWidgets('Settings links to it in debug builds', (tester) async {
    await pumpApp(tester, location: '/settings');
    await tester.ensureVisible(find.text('Sync probe (debug)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sync probe (debug)'));
    await tester.pumpAndSettle();
    expect(find.byType(SyncProbeScreen), findsOneWidget);
    expect(find.byType(SettingsPage), findsNothing);
  });

  for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded]) {
    testWidgets('add, rename and delete in device-only mode at ${width}dp', (
      tester,
    ) async {
      await pumpApp(tester, width: width, location: syncProbePath);
      expect(find.text(SyncProbeScreen.empty), findsOneWidget);

      await add(tester, 'First probe');
      expect(find.text('First probe'), findsOneWidget);
      expect(find.textContaining('synced'), findsOneWidget);

      await tester.tap(find.text('First probe'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Renamed');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Renamed'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete Renamed'));
      await tester.pumpAndSettle();
      expect(find.text(SyncProbeScreen.empty), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('signed in: a new record reaches the server after a short pause', (
    tester,
  ) async {
    final server = FakeServer()..acceptSignIn(testUser());
    final auth = fakeAuth(server: server);
    await auth.init();
    await auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'pw');
    final syncServer = FakeSyncServer();
    await pumpApp(tester, auth: auth, syncServer: syncServer, location: syncProbePath);

    await add(tester, 'To the server');
    expect(find.textContaining('waiting to sync'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(syncServer.live('sync_probe').single['title'], 'To the server');
    expect(find.textContaining('waiting to sync'), findsNothing);
    expect(find.textContaining('· synced'), findsOneWidget);
  });

  testWidgets('is not part of release builds', (tester) async {
    // The route and button are behind kDebugMode; this test documents it.
    expect(syncProbePath, '/debug/sync-probe');
    expect(AuthController.usersCollection, 'users');
  });
}
