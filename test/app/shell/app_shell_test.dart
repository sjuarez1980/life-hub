import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/quick_actions.dart';
import 'package:life_hub/app/shell/section_rail.dart';
import 'package:life_hub/app/shell/side_menu.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:life_hub/features/capture/quick_add.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('compact (400dp)', () {
    testWidgets('shows the bottom bar and a FAB, no rail or menu', (
      tester,
    ) async {
      await pumpApp(tester, width: TestWidths.compact);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(SideMenu), findsNothing);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Add'), findsNothing);
      for (final label in ['Dashboard', 'Calendar', 'Today', 'Lists', 'More']) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('bottom bar tabs open their sections', (tester) async {
      await pumpApp(tester, width: TestWidths.compact);
      for (final (label, path) in [
        ('Calendar', '/monthly'),
        ('Today', '/daily'),
        ('Lists', '/lists'),
        ('Dashboard', '/'),
      ]) {
        // The bar's own label: the Monthly page has a Today button too.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
        );
        await tester.pumpAndSettle();
        expect(currentPath(tester), path);
      }
    });

    testWidgets('More opens a drawer listing every section', (tester) async {
      await pumpApp(tester, width: TestWidths.compact);
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      final drawer = find.byType(NavigationDrawer);
      expect(drawer, findsOneWidget);
      expect(
        find.descendant(
          of: drawer,
          matching: find.byType(NavigationDrawerDestination),
        ),
        findsNWidgets(AppSection.values.length),
      );

      await tester.tap(
        find.descendant(of: drawer, matching: find.text('Recipes')),
      );
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/recipes');
      expect(find.byType(NavigationDrawer), findsNothing);
    });

    testWidgets('a section without its own tab highlights More', (
      tester,
    ) async {
      await pumpApp(tester, width: TestWidths.compact, location: '/finances');
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 4);
    });

    testWidgets('FAB opens Quick Add', (tester) async {
      await pumpApp(tester, width: TestWidths.compact);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(QuickAdd), findsOneWidget);
    });
  });

  group('medium (700dp)', () {
    testWidgets('shows an icon-only rail and a header add button', (
      tester,
    ) async {
      await pumpApp(tester, width: TestWidths.medium);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(SideMenu), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Add'), findsOneWidget);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
      expect(rail.destinations, hasLength(AppSection.values.length));
    });

    testWidgets('rail icons have tooltips', (tester) async {
      await pumpApp(tester, width: TestWidths.medium);
      expect(find.byTooltip('Health & Wellness'), findsOneWidget);
    });

    testWidgets('menu button expands the rail to show labels', (tester) async {
      await pumpApp(tester, width: TestWidths.medium);
      await tester.tap(find.byTooltip('Show labels'));
      await tester.pumpAndSettle();
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
      expect(find.byTooltip('Hide labels'), findsOneWidget);
    });

    testWidgets('rail destinations navigate', (tester) async {
      await pumpApp(tester, width: TestWidths.medium);
      await tester.tap(find.byIcon(AppSection.work.icon));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/work');
    });

    testWidgets('a short window scrolls the rail instead of overflowing', (
      tester,
    ) async {
      await pumpApp(tester, width: TestWidths.medium, height: 500);
      expect(tester.takeException(), isNull);
    });
  });

  group('expanded (1280dp)', () {
    testWidgets('shows the full side menu', (tester) async {
      await pumpApp(tester);
      expect(find.byType(SideMenu), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('LH'), findsOneWidget);
      expect(find.text('Plan it.\nDo it.\nLove this life.'), findsOneWidget);
      expect(find.text('You got this ♡'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Add'), findsOneWidget);
    });

    testWidgets('side menu items navigate', (tester) async {
      await pumpApp(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(SideMenu),
          matching: find.text('Notes'),
        ),
      );
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/notes');
    });

    testWidgets('collapse button shrinks the menu and saves the choice', (
      tester,
    ) async {
      final store = InMemorySideMenuStore();
      await pumpApp(tester, store: store);

      await tester.tap(find.byTooltip('Collapse menu'));
      await tester.pumpAndSettle();
      expect(find.byType(SideMenu), findsNothing);
      expect(find.byType(SectionRail), findsOneWidget);
      expect(store.collapsed, isTrue);

      await tester.tap(find.byTooltip('Expand menu'));
      await tester.pumpAndSettle();
      expect(find.byType(SideMenu), findsOneWidget);
      expect(store.collapsed, isFalse);
    });

    testWidgets('a saved collapsed choice is restored on start', (
      tester,
    ) async {
      await pumpApp(tester, store: InMemorySideMenuStore(collapsed: true));
      expect(find.byType(SideMenu), findsNothing);
      expect(find.byType(SectionRail), findsOneWidget);
    });

    testWidgets('works on a short window and at 1920px wide', (tester) async {
      await pumpApp(tester, height: 600);
      expect(tester.takeException(), isNull);
      await pumpApp(tester, width: 1920, height: 1080);
      expect(tester.takeException(), isNull);
    });
  });

  group('keyboard shortcuts', () {
    testWidgets('Ctrl+K opens search and N opens quick add', (tester) async {
      await pumpApp(tester, shortcuts: true);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(find.text(QuickActions.searchComingSoon), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      expect(find.byType(QuickAdd), findsOneWidget);
    });

    // In a real browser, focus often sits at the root, above the shell.
    testWidgets('shortcuts still work when focus is at the root', (
      tester,
    ) async {
      await pumpApp(tester, shortcuts: true);
      FocusManager.instance.rootScope.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      expect(find.byType(QuickAdd), findsOneWidget);
    });

    testWidgets('shortcuts are off when disabled', (tester) async {
      await pumpApp(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      expect(find.byType(QuickAdd), findsNothing);
    });
  });
}
