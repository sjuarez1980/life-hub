import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/household/home_overview_view.dart';
import 'package:life_hub/features/household/household_page.dart';
import 'package:life_hub/features/household/maintenance_views.dart';
import 'package:life_hub/features/household/project_views.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/home_overview_seed.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<OverviewSeedIds> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 2600,
    bool seed = false,
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      location: '/household',
      overrides: [clockProvider.overrideWithValue(() => overviewNow)],
    );
    await settle(tester);
    final ids = OverviewSeedIds();
    if (seed) {
      final c = ProviderScope.containerOf(tester.element(find.byType(HomeOverview)));
      for (final step in overviewSeed(ids)) {
        await tester.runAsync(() => step(c));
        await settle(tester);
      }
    }
    return ids;
  }

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder inCard(Type card, Finder matching) =>
      find.descendant(of: find.byType(card), matching: matching);

  for (final (width, columns) in [(400.0, 1), (700.0, 2), (1280.0, 3), (1920.0, 3)]) {
    testWidgets('at ${width.toInt()}px: empty states in $columns column(s)', (tester) async {
      await start(tester, width: width);
      expect(find.byType(HouseholdPage), findsOneWidget);
      for (final text in [
        ActiveProjectsCard.empty,
        HomeTasksDueCard.empty,
        UpcomingMaintenanceCard.empty,
        HouseholdShoppingCard.empty,
        CleaningScheduleCard.noRoutines,
        SeasonalRemindersCard.empty('Winter'),
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      // Cards side by side share a top edge.
      final tops = {
        for (final card in [ActiveProjectsCard, HomeTasksDueCard, UpcomingMaintenanceCard])
          tester.getTopLeft(find.byType(card)).dy,
      };
      expect(tops.length, columns == 3 ? 1 : (columns == 2 ? 2 : 3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('at ${width.toInt()}px: a typical household', (tester) async {
      await start(tester, width: width, seed: true);
      expect(inCard(ActiveProjectsCard, find.text('Repaint the hallway')), findsOneWidget);
      expect(inCard(ActiveProjectsCard, find.text('Hallway · 1 of 5 tasks done')), findsOneWidget);
      expect(inCard(ActiveProjectsCard, find.text('Build a deck')), findsOneWidget);
      expect(inCard(HomeTasksDueCard, find.byType(CheckboxListTile)), findsNWidgets(3));
      expect(inCard(HomeTasksDueCard, find.text('Hang pictures')), findsNothing);
      expect(inCard(UpcomingMaintenanceCard, find.byType(ListTile)), findsNWidgets(2));
      expect(inCard(HouseholdShoppingCard, find.text('Hardware store (2)')), findsOneWidget);
      expect(inCard(CleaningScheduleCard, find.text('Run the dishwasher')), findsOneWidget);
      expect(inCard(CleaningScheduleCard, find.text('Take out the trash')), findsOneWidget);
      expect(inCard(CleaningScheduleCard, find.text('Tomorrow')), findsOneWidget);
      expect(inCard(CleaningScheduleCard, find.text('Fri')), findsOneWidget);
      expect(find.text('Seasonal reminders · Winter'), findsOneWidget);
      expect(inCard(SeasonalRemindersCard, find.text('Vacuum furnace vents')), findsOneWidget);
      expect(inCard(CleaningScheduleCard, find.text('Vacuum furnace vents')), findsNothing);
      expect(inCard(SeasonalRemindersCard, find.text('Radon test')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tasks: overdue first and ticked off with one tap', (tester) async {
    final ids = await start(tester, seed: true);
    final tiles = inCard(HomeTasksDueCard, find.byType(CheckboxListTile));
    expect(find.descendant(of: tiles.first, matching: find.text('Tape the trim')), findsOneWidget);
    await tapIn(
      tester,
      inCard(HomeTasksDueCard, find.widgetWithText(CheckboxListTile, 'Tape the trim')),
    );
    final task = (await tester.runAsync(
      () => (db.select(db.tasks)..where((t) => t.id.equals(ids.overdueTask!))).getSingle(),
    ))!;
    expect(task.status, TaskStatus.completed);
    expect(inCard(HomeTasksDueCard, find.byType(CheckboxListTile)), findsNWidgets(2));
    expect(inCard(ActiveProjectsCard, find.text('Hallway · 2 of 5 tasks done')), findsOneWidget);
  });

  testWidgets('shopping and today’s routines tick off from the overview', (tester) async {
    final ids = await start(tester, seed: true);
    await tapIn(tester, inCard(HouseholdShoppingCard, find.text('1 box Wood screws')));
    final screws = (await tester.runAsync(
      () => (db.select(db.listItems)..where((i) => i.id.equals(ids.screws!))).getSingle(),
    ))!;
    expect(screws.checked, isTrue);
    expect(inCard(HouseholdShoppingCard, find.text('Hardware store (1)')), findsOneWidget);

    await tapIn(
      tester,
      inCard(CleaningScheduleCard, find.widgetWithText(CheckboxListTile, 'Run the dishwasher')),
    );
    final done = (await tester.runAsync(() => db.select(db.routineCompletions).get()))!;
    expect(done.single.routineId, ids.dishes);
  });

  testWidgets('a project, a maintenance item and the tabs open from the overview', (tester) async {
    final ids = await start(tester, seed: true);
    await tapIn(tester, inCard(ActiveProjectsCard, find.text('Repaint the hallway')));
    expect(routerOf(tester).state.uri.path, projectPath(ids.hallway!));

    routerOf(tester).go('/household');
    await settle(tester);
    await tapIn(tester, inCard(UpcomingMaintenanceCard, find.text('Replace furnace filter')));
    expect(routerOf(tester).state.uri.path, maintenancePath(ids.filter!));

    routerOf(tester).go('/household');
    await settle(tester);
    await tapIn(tester, inCard(ActiveProjectsCard, find.text(seeAll)));
    expect(routerOf(tester).state.uri.path, HouseholdPaths.projects);
    await tapIn(tester, find.text(HouseholdTab.overview.label));
    expect(routerOf(tester).state.uri.path, '/household');
    expect(find.byType(HomeOverview), findsOneWidget);
  });
}
