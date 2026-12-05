import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app.dart';
import 'package:life_hub/app/planner_setups.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/connect_controller.dart';
import 'package:life_hub/core/sync/sync_backend.dart';
import 'package:life_hub/core/sync/sync_controller.dart';
import 'package:life_hub/features/reminders/reminder_providers.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_sync_backend.dart';

/// Window widths (dp) used to test each layout size.
abstract final class TestWidths {
  static const double compact = 400;
  static const double medium = 700;
  static const double expanded = 1280;
}

/// An Android debug build.
const androidDebug = AppEnvironment(isWeb: false, isDebug: true);

/// A web debug build.
const webDebug = AppEnvironment(isWeb: true, isDebug: true);

/// A PocketBase factory that fails the test if anything tries to connect.
PocketBaseFactory get noServerAllowed =>
    (url, store) => throw StateError('Unexpected server connection to $url');

/// A device-only [AuthController], already initialized: the app opens
/// straight into the shell and never touches the network.
Future<AuthController> deviceOnlyAuth({
  AppEnvironment environment = androidDebug,
}) async {
  final auth = AuthController(
    prefs: InMemoryAuthPrefs(
      mode: AppMode.deviceOnly,
      deviceProfileId: 'testprofile0001',
    ),
    sessions: InMemorySessionStorage(),
    environment: environment,
    pocketBaseFactory: noServerAllowed,
  );
  await auth.init();
  return auth;
}

/// Pumps the whole app at [width] x [height] logical pixels. Without [auth]
/// the app runs in device-only mode. [reminders] stands in for the phone's
/// notification scheduler. The controller is disposed when the
/// test ends (stopping its refresh timer), so tests must not dispose it.
Future<void> pumpApp(
  WidgetTester tester, {
  double width = TestWidths.expanded,
  double height = 900,
  String location = '/',
  SideMenuStore? store,
  bool shortcuts = false,
  AuthController? auth,
  AppDatabase? database,
  FakeSyncServer? syncServer,
  ConnectBackendFactory? connectBackendFor,
  ReminderScheduler reminders = const NoReminderScheduler(),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = auth ?? await deviceOnlyAuth();
  addTearDown(controller.dispose);
  final sync = testSyncController(
    controller,
    database: database,
    server: syncServer,
    connectBackendFor: connectBackendFor,
  );
  // Runs before the controller and database are closed (tear-downs run
  // last-registered first): unmount the app and let drift finish closing
  // its live queries, or closing the database waits forever.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
  await tester.pumpWidget(
    LifeHubApp(
      auth: controller,
      sync: sync,
      sideMenuStore: store ?? InMemorySideMenuStore(),
      initialLocation: location,
      enableKeyboardShortcuts: shortcuts,
      overrides: [
        // No phone notifications in widget tests unless a test brings a
        // fake scheduler.
        reminderSchedulerProvider.overrideWithValue(reminders),
        ...overrides,
      ],
    ),
  );
  await tester.pumpAndSettle();
}

/// A [SyncController] for widget tests: an in-memory database (unless
/// [database] is given) and, when signed in, a [FakeSyncBackend] instead of
/// a real server. Disposed (and the database closed) when the test ends.
SyncController testSyncController(
  AuthController auth, {
  AppDatabase? database,
  FakeSyncServer? server,
  ConnectBackendFactory? connectBackendFor,
}) {
  final db = database ?? memoryDatabase();
  final fakeServer = server ?? FakeSyncServer();
  final sync = SyncController(
    db: db,
    auth: auth,
    backendFor: (state, auth) {
      final real = defaultBackendFor(state, auth);
      return real == null || real is NoSyncBackend
          ? real
          : FakeSyncBackend(fakeServer);
    },
    connectBackendFor: connectBackendFor ?? (_) => FakeSyncBackend(fakeServer),
    watchLifecycle: false,
    setups: plannerSetups,
    log: (_) {},
  );
  addTearDown(() async {
    sync.dispose();
    if (database == null) await db.close();
  });
  return sync;
}

/// The app's router, for checking or changing the current location.
GoRouter routerOf(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first));

String currentPath(WidgetTester tester) =>
    routerOf(tester).routerDelegate.currentConfiguration.uri.path;

/// The full current location, including any query.
String currentLocation(WidgetTester tester) =>
    routerOf(tester).routerDelegate.currentConfiguration.uri.toString();
