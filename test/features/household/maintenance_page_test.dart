import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/daily/daily_page.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';
import 'package:life_hub/features/household/household_page.dart';
import 'package:life_hub/features/household/maintenance_detail.dart';
import 'package:life_hub/features/household/maintenance_editor.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/household/maintenance_views.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/reminders/reminder_center.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  /// Sunday 6 December 2026, midday.
  final now = DateTime(2026, 12, 6, 12);
  final today = LocalDate(2026, 12, 6);
  PickedFile? nextPick;

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 1200,
    String location = '/household/maintenance',
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    nextPick = null;
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      location: location,
      overrides: [
        clockProvider.overrideWithValue(() => now),
        noteFilePickerProvider.overrideWithValue(({required image}) async => nextPick),
      ],
    );
    await settle(tester);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  Future<T> act<T>(WidgetTester tester, Future<T> Function(ProviderContainer c) change) async {
    final result = await tester.runAsync(() => change(container(tester)));
    await settle(tester);
    return result as T;
  }

  Future<String> addItem(
    WidgetTester tester,
    String name, {
    LocalDate? next,
    int count = 3,
    IntervalUnit unit = IntervalUnit.months,
    String? provider,
    String? phone,
  }) => act(
    tester,
    (c) => c
        .read(maintenanceRepositoryProvider)
        .add(
          MaintenanceItemsCompanion(
            name: Value(name),
            intervalCount: Value(count),
            intervalUnit: Value(unit),
            nextDue: Value(next),
            providerName: Value(provider),
            providerPhone: Value(phone),
          ),
        ),
  );

  Future<MaintenanceItemRecord> stored(WidgetTester tester, String id) async =>
      (await tester.runAsync(
        () => (db.select(db.maintenanceItems)..where((i) => i.id.equals(id))).getSingle(),
      ))!;

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  /// The Mark done dialog's save button.
  final doneButton = find.descendant(
    of: find.byType(MarkDoneDialog),
    matching: find.widgetWithText(FilledButton, MarkDoneDialog.saveLabel),
  );

  group('Maintenance', () {
    for (final width in [400.0, 700.0, 1280.0, 1920.0]) {
      testWidgets('at ${width.toInt()}px: empty state, starter checklist, groups', (tester) async {
        await start(tester, width: width);
        expect(find.text(HouseholdPage.maintenanceEmpty), findsOneWidget);
        expect(find.byType(MaintenanceTile), findsNothing);

        await tapIn(tester, find.text(HouseholdPage.starterLabel));
        expect(find.byType(StarterChecklistDialog), findsOneWidget);
        // Nothing is added until something is picked.
        final add = find.descendant(
          of: find.byType(StarterChecklistDialog),
          matching: find.widgetWithText(FilledButton, StarterChecklistDialog.addLabel(0)),
        );
        expect(tester.widget<FilledButton>(add).onPressed, isNull);
        await tapIn(tester, find.text('Replace furnace filter'));
        await tapIn(tester, find.text('Sprinkler system blowout'));
        await tapIn(tester, find.widgetWithText(FilledButton, StarterChecklistDialog.addLabel(2)));

        expect(find.byType(MaintenanceTile), findsNWidgets(2));
        expect(find.text('Due soon (1)'), findsOneWidget);
        expect(find.text('Later (1)'), findsOneWidget);
        expect(find.textContaining('Due today'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the starter checklist marks what is already added', (tester) async {
      await start(tester);
      await act(
        tester,
        (c) => c.read(maintenanceRepositoryProvider).addStarters([starterTasks.first], today),
      );
      await tapIn(tester, find.text(HouseholdPage.starterLabel));
      final tile = find.widgetWithText(CheckboxListTile, starterTasks.first.name);
      expect(tester.widget<CheckboxListTile>(tile).value, isTrue);
      expect(tester.widget<CheckboxListTile>(tile).onChanged, isNull);
      expect(find.textContaining(StarterChecklistDialog.added), findsOneWidget);
    });

    testWidgets('Projects and Maintenance switch between the two', (tester) async {
      await start(tester, location: '/household/projects');
      expect(find.text(HouseholdPage.maintenanceEmpty), findsNothing);
      await tapIn(tester, find.text(HouseholdPage.maintenanceLabel));
      expect(routerOf(tester).state.uri.path, maintenanceListPath);
      expect(find.text(HouseholdPage.maintenanceEmpty), findsOneWidget);
      await tapIn(tester, find.text(HouseholdPage.projectsLabel));
      expect(routerOf(tester).state.uri.path, '/household/projects');
    });

    testWidgets('a new item from the editor opens on its own page', (tester) async {
      await start(tester);
      await tapIn(tester, find.widgetWithText(FilledButton, HouseholdPage.addItemLabel));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text(MaintenanceEditor.nameRequired), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, MaintenanceEditor.nameLabel),
        'Clean range hood filter',
      );
      await tester.enterText(find.widgetWithText(TextField, MaintenanceEditor.everyLabel), '0');
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text(MaintenanceEditor.badInterval), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, MaintenanceEditor.everyLabel), '6');
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.byType(MaintenanceDetail), findsOneWidget);
      expect(find.text('Clean range hood filter'), findsOneWidget);
      expect(find.text('Every 6 years'), findsOneWidget);
      // First due today until it is marked done.
      expect(find.text('Due today'), findsOneWidget);
    });

    testWidgets('marking an overdue item done records it and moves it out of Overdue', (
      tester,
    ) async {
      await start(tester);
      final id = await addItem(tester, 'Furnace filter', next: today.addDays(-5));
      expect(find.text('Overdue (1)'), findsOneWidget);
      expect(find.textContaining('5 days overdue'), findsOneWidget);

      await tapIn(tester, find.byTooltip(MaintenanceTile.markDoneTooltip('Furnace filter')));
      expect(find.text(MarkDoneDialog.title('Furnace filter')), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, MarkDoneDialog.costLabel), 'abc');
      await tapIn(tester, doneButton);
      expect(find.text(MarkDoneDialog.badCost), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, MarkDoneDialog.costLabel), '24.99');
      await tester.enterText(find.widgetWithText(TextField, MarkDoneDialog.notesLabel), 'MERV 11');
      await tapIn(tester, doneButton);

      final item = await stored(tester, id);
      expect((item.lastCompleted, item.nextDue), (today, LocalDate(2027, 3, 6)));
      expect(find.textContaining('Next due'), findsOneWidget);
      expect(find.text('Overdue (1)'), findsNothing);
      expect(find.textContaining('Due Mar 6, 2027'), findsOneWidget);

      await tapIn(tester, find.text('Furnace filter'));
      expect(find.byType(MaintenanceDetail), findsOneWidget);
      expect(find.text('Done once · \$24.99 spent'), findsOneWidget);
      expect(find.text('MERV 11'), findsOneWidget);
    });

    testWidgets('a receipt picked while marking done joins the history and receipts', (
      tester,
    ) async {
      await start(tester);
      final id = await addItem(
        tester,
        'Water heater flush',
        next: today,
        count: 1,
        unit: IntervalUnit.years,
      );
      routerOf(tester).go(maintenancePath(id));
      await settle(tester);
      expect(find.text(MaintenanceHistoryCard.empty), findsOneWidget);
      expect(find.text(MaintenanceReceiptsCard.empty), findsOneWidget);

      await tapIn(tester, find.widgetWithText(FilledButton, MaintenanceScheduleCard.markDoneLabel));
      nextPick = (name: 'plumber.pdf', bytes: Uint8List.fromList([1, 2, 3]), mimeType: null);
      await tapIn(tester, find.text(MarkDoneDialog.receiptLabel));
      expect(find.text('plumber.pdf'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, MarkDoneDialog.costLabel), '180');
      await tapIn(tester, doneButton);

      expect(find.text('Done once · \$180 spent'), findsOneWidget);
      expect(find.byType(ReceiptTile), findsOneWidget);
      expect(find.text('plumber.pdf'), findsOneWidget);
      expect(find.byIcon(Icons.receipt_long_outlined), findsWidgets);
      expect((await stored(tester, id)).nextDue, LocalDate(2027, 12, 6));
    });

    testWidgets('detail: provider phone copies; receipts add and delete; history deletes', (
      tester,
    ) async {
      await start(tester);
      final id = await addItem(
        tester,
        'Sprinkler blowout',
        next: today,
        unit: IntervalUnit.years,
        provider: 'Front Range Irrigation',
        phone: '303-555-0100',
      );
      await act(
        tester,
        (c) => c
            .read(maintenanceRepositoryProvider)
            .markDone(id, date: LocalDate(2025, 10, 8), costCents: 8500),
      );
      routerOf(tester).go(maintenancePath(id));
      await settle(tester);
      expect(find.text('Front Range Irrigation'), findsOneWidget);
      await tapIn(tester, find.byTooltip(MaintenanceProviderCard.copyTooltip));
      expect(find.text(MaintenanceProviderCard.copied), findsOneWidget);

      nextPick = (name: 'warranty.png', bytes: Uint8List.fromList([9, 9, 9]), mimeType: null);
      await tapIn(tester, find.text(MaintenanceReceiptsCard.addLabel));
      expect(find.byType(ReceiptTile), findsOneWidget);
      await tapIn(tester, find.byTooltip(MaintenanceReceiptsCard.removeTooltip('warranty.png')));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(find.byType(ReceiptTile), findsNothing);

      expect(find.text('Done once · \$85 spent'), findsOneWidget);
      await tapIn(tester, find.byIcon(Icons.delete_outline));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text(MaintenanceHistoryCard.empty), findsOneWidget);
    });

    testWidgets('deleting an item from its editor returns to the list', (tester) async {
      await start(tester);
      final id = await addItem(tester, 'Gutters', next: today.addDays(40));
      routerOf(tester).go(maintenancePath(id));
      await settle(tester);
      await tapIn(tester, find.byTooltip(MaintenanceDetail.editTooltip));
      await tapIn(tester, find.byTooltip('Delete'));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text(MaintenanceDetail.gone), findsOneWidget);
      await tapIn(tester, find.byTooltip(MaintenanceDetail.backTooltip));
      expect(find.text(HouseholdPage.maintenanceEmpty), findsOneWidget);
    });
  });

  group('on the calendar and in reminders', () {
    testWidgets('an item due today shows on the Daily page and opens from there', (tester) async {
      await start(tester);
      final id = await addItem(tester, 'Test smoke detectors', next: today, count: 1);
      await addItem(tester, 'Clean gutters', next: today.addDays(20));
      routerOf(tester).go('/daily');
      await settle(tester);
      expect(find.byType(DailyPage), findsOneWidget);
      expect(find.text('Test smoke detectors'), findsWidgets);
      expect(find.text('Clean gutters'), findsNothing);
      await tapIn(tester, find.text('Test smoke detectors').first);
      expect(routerOf(tester).state.uri.path, maintenancePath(id));
    });

    testWidgets('the reminder center lists overdue maintenance and the bell counts it', (
      tester,
    ) async {
      await start(tester);
      final id = await addItem(tester, 'Replace furnace filter', next: today.addDays(-3));
      await tapIn(tester, find.byTooltip('Reminders, 1 overdue'));
      final center = find.byType(ReminderCenter);
      expect(find.descendant(of: center, matching: find.text('Overdue (1)')), findsOneWidget);
      expect(
        find.descendant(of: center, matching: find.text('Replace furnace filter')),
        findsOneWidget,
      );
      await tapIn(tester, find.textContaining('Was due'));
      expect(routerOf(tester).state.uri.path, maintenancePath(id));
    });
  });
}
