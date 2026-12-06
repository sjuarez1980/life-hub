import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/gallery/design_gallery_screen.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/side_menu.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/features/calendar/monthly/monthly_page.dart';
import 'package:life_hub/features/daily/daily_page.dart';
import 'package:life_hub/features/dashboard/dashboard_page.dart';
import 'package:life_hub/features/household/home_overview_view.dart';
import 'package:life_hub/features/lists/lists_page.dart';
import 'package:life_hub/features/notes/notes_page.dart';
import 'package:life_hub/features/settings/settings_page.dart';
import 'package:life_hub/features/weekly/weekly_page.dart';

import '../../helpers/pump_app.dart';

/// What each section shows: its own page where one is built, otherwise
/// its empty state.
Finder pageOf(AppSection section) => switch (section) {
  AppSection.dashboard => find.byType(DashboardPage),
  AppSection.settings => find.byType(SettingsPage),
  AppSection.monthly => find.byType(MonthlyPage),
  AppSection.weekly => find.byType(WeeklyPage),
  AppSection.daily => find.byType(DailyPage),
  AppSection.notes => find.byType(NotesPage),
  AppSection.lists => find.byType(ListsPage),
  AppSection.household => find.byType(HomeOverview),
  _ => find.text(section.emptyMessage),
};

void main() {
  test('every section has a unique path', () {
    final paths = AppSection.values.map((s) => s.path).toSet();
    expect(paths, hasLength(AppSection.values.length));
    expect(AppSection.dashboard.path, '/');
  });

  // Opening the app at a path is what happens when a web address is typed
  // straight into the browser.
  for (final section in AppSection.values) {
    testWidgets('${section.path} opens ${section.label}', (tester) async {
      await pumpApp(tester, location: section.path);

      expect(currentPath(tester), section.path);
      if (section == AppSection.dashboard) {
        expect(find.textContaining('Good '), findsOneWidget);
      } else {
        expect(find.widgetWithText(ScriptTitle, section.label), findsOneWidget);
      }
      expect(pageOf(section), findsOneWidget);
      if (!{
        AppSection.dashboard,
        AppSection.settings,
        AppSection.monthly,
        AppSection.weekly,
        AppSection.daily,
        AppSection.notes,
        AppSection.lists,
        AppSection.household,
      }.contains(section)) {
        expect(find.byType(EmptyState), findsOneWidget);
      }

      final item = find.descendant(
        of: find.byType(SideMenu),
        matching: find.text(section.label),
      );
      expect(
        tester.getSemantics(item).getSemanticsData().flagsCollection.isSelected,
        Tristate.isTrue,
      );
    });
  }

  testWidgets('navigating with go() updates the page and the address', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final section in AppSection.values.reversed) {
      routerOf(tester).go(section.path);
      await tester.pumpAndSettle();
      expect(currentPath(tester), section.path);
      expect(pageOf(section), findsOneWidget);
    }
  });

  testWidgets('an unknown address shows Page not found with a way home', (
    tester,
  ) async {
    await pumpApp(tester, location: '/no-such-page');
    expect(find.text('Page not found'), findsOneWidget);
    await tester.tap(find.text('Go to Dashboard'));
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/');
  });

  testWidgets('Settings links to the design gallery in debug builds', (
    tester,
  ) async {
    await pumpApp(tester, location: '/settings');
    await tester.ensureVisible(find.text('Design gallery (debug)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Design gallery (debug)'));
    await tester.pumpAndSettle();
    expect(find.byType(DesignGalleryScreen), findsOneWidget);
  });
}
