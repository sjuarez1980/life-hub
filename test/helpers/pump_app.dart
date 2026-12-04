import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:material_ui/material_ui.dart';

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
/// the app runs in device-only mode. The controller is disposed when the
/// test ends (stopping its refresh timer), so tests must not dispose it.
Future<void> pumpApp(
  WidgetTester tester, {
  double width = TestWidths.expanded,
  double height = 900,
  String location = '/',
  SideMenuStore? store,
  bool shortcuts = false,
  AuthController? auth,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = auth ?? await deviceOnlyAuth();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    LifeHubApp(
      auth: controller,
      sideMenuStore: store ?? InMemorySideMenuStore(),
      initialLocation: location,
      enableKeyboardShortcuts: shortcuts,
    ),
  );
  await tester.pumpAndSettle();
}

/// The app's router, for checking or changing the current location.
GoRouter routerOf(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first));

String currentPath(WidgetTester tester) =>
    routerOf(tester).routerDelegate.currentConfiguration.uri.path;

/// The full current location, including any query.
String currentLocation(WidgetTester tester) =>
    routerOf(tester).routerDelegate.currentConfiguration.uri.toString();
