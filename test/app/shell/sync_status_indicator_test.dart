import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/shell/sync_status_indicator.dart';
import 'package:life_hub/app/sync_scope.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/sync/sync_status.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  group('device-only', () {
    for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded]) {
      testWidgets('says "On this device only" at ${width}dp', (tester) async {
        await pumpApp(tester, width: width, location: '/daily');
        final indicator = find.byType(SyncStatusIndicator);
        expect(indicator, findsOneWidget);
        final words = find.text(SyncStatusIndicator.deviceOnlyLabel);
        // Compact windows show the icon only; the words are in the tooltip.
        expect(words, width == TestWidths.compact ? findsNothing : findsOneWidget);
        expect(find.byTooltip(SyncStatusIndicator.deviceOnlyHelp), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('signed in', () {
    late FakeServer server;
    late AuthController auth;
    late FakeSyncServer syncServer;

    setUp(() async {
      server = FakeServer()..acceptSignIn(testUser());
      auth = fakeAuth(server: server);
      await auth.init();
      await auth.signIn(
        serverUrl: testServer,
        email: 'alex@example.com',
        password: 'correct-horse',
      );
      syncServer = FakeSyncServer();
    });

    void show(WidgetTester tester, SyncStatus status) {
      final sync = SyncScope.read(tester.element(find.byType(SyncStatusIndicator)));
      sync.service!.status.value = status;
    }

    testWidgets('shows synced after the first sync', (tester) async {
      await pumpApp(tester, auth: auth, syncServer: syncServer, location: '/daily');
      expect(find.text(SyncStatusIndicator.syncedLabel), findsOneWidget);
    });

    testWidgets('shows syncing, offline and error', (tester) async {
      await pumpApp(tester, auth: auth, syncServer: syncServer, location: '/daily');

      show(tester, const SyncStatus(SyncPhase.syncing));
      await tester.pump();
      expect(find.text(SyncStatusIndicator.syncingLabel), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      show(tester, const SyncStatus(SyncPhase.offline, pending: 3));
      await tester.pump();
      expect(find.text(SyncStatusIndicator.offlineLabel), findsOneWidget);
      expect(
        find.byTooltip('${SyncStatusIndicator.offlineHelp} 3 changes waiting.'),
        findsOneWidget,
      );

      show(tester, const SyncStatus(SyncPhase.error, message: 'Server said no.'));
      await tester.pump();
      expect(find.text(SyncStatusIndicator.errorLabel), findsOneWidget);
      expect(find.byTooltip('Server said no. Tap to try again.'), findsOneWidget);
    });

    testWidgets('tapping the error retries', (tester) async {
      await pumpApp(tester, auth: auth, syncServer: syncServer, location: '/daily');
      show(tester, const SyncStatus(SyncPhase.error, message: 'Broken.'));
      await tester.pump();

      await tester.tap(find.text(SyncStatusIndicator.errorLabel));
      await tester.pumpAndSettle();
      expect(find.text(SyncStatusIndicator.syncedLabel), findsOneWidget);
    });

    for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded]) {
      testWidgets('fits the header at ${width}dp', (tester) async {
        await pumpApp(
          tester,
          auth: auth,
          syncServer: syncServer,
          width: width,
          location: '/daily',
        );
        show(tester, const SyncStatus(SyncPhase.error, message: 'Broken.'));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
