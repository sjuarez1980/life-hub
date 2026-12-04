import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app.dart';
import 'package:life_hub/app/shell/app_shell.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Window widths (dp) used to test each layout size.
abstract final class TestWidths {
  static const double compact = 400;
  static const double medium = 700;
  static const double expanded = 1280;
}

/// Pumps the whole app at [width] x [height] logical pixels.
Future<void> pumpApp(
  WidgetTester tester, {
  double width = TestWidths.expanded,
  double height = 900,
  String location = '/',
  SideMenuStore? store,
  bool shortcuts = false,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LifeHubApp(
      sideMenuStore: store ?? InMemorySideMenuStore(),
      initialLocation: location,
      enableKeyboardShortcuts: shortcuts,
    ),
  );
  await tester.pumpAndSettle();
}

/// The app's router, for checking or changing the current location.
GoRouter routerOf(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(AppShell)));

String currentPath(WidgetTester tester) =>
    routerOf(tester).routerDelegate.currentConfiguration.uri.path;
