import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/daily/daily_page.dart';
import 'package:life_hub/features/household/household_page.dart';
import 'package:life_hub/features/household/inventory_views.dart';
import 'package:life_hub/features/household/routine_editor.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:life_hub/features/household/routine_views.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/reminders/reminder_center.dart';
import 'package:life_hub/features/settings/settings_sections.dart';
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
    String location = '/household/routines',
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

  Future<String> addRoutine(
    WidgetTester tester,
    String name, {
    RoutineFrequency frequency = RoutineFrequency.daily,
    List<int> days = const [],
    int? dayOfMonth,
  }) => act(
    tester,
    (c) => c
        .read(routineRepositoryProvider)
        .add(
          RoutinesCompanion(
            name: Value(name),
            frequency: Value(frequency),
            days: Value(days),
            dayOfMonth: Value(dayOfMonth),
          ),
        ),
  );

  Future<List<RoutineCompletionRecord>> completions(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.routineCompletions).get()))!
          .where((c) => !c.deleted)
          .toList();

  Future<void> turnOnInventory(WidgetTester tester) =>
      act(tester, (c) => c.read(userSettingsRepositoryProvider).setShowInventory(true));

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  group('Routines', () {
    for (final width in [400.0, 700.0, 1280.0, 1920.0]) {
      testWidgets('at ${width.toInt()}px: empty state, then a board by frequency', (tester) async {
        await start(tester, width: width);
        expect(find.text(HouseholdPage.routinesEmpty), findsOneWidget);
        await addRoutine(tester, 'Dishes');
        await addRoutine(tester, 'Trash', frequency: RoutineFrequency.weekly, days: [1, 4]);
        expect(find.byType(RoutineBoard), findsOneWidget);
        expect(find.text('Daily (1)'), findsOneWidget);
        expect(find.text('Weekly (1)'), findsOneWidget);
        expect(find.byType(StreakDots), findsNWidgets(2));
        expect(find.text('Not done in 30 days'), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a new routine from the editor; weekly needs a day', (tester) async {
      await start(tester);
      await tapIn(tester, find.widgetWithText(FilledButton, HouseholdPage.addRoutineLabel));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text(RoutineEditor.nameRequired), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, RoutineEditor.nameLabel),
        'Take out trash',
      );
      await tapIn(tester, find.widgetWithText(ChoiceChip, 'Weekly'));
      expect(find.text(RoutineEditor.daysRequired), findsOneWidget);
      await tapIn(tester, find.widgetWithText(FilterChip, 'Mon'));
      await tapIn(tester, find.widgetWithText(FilterChip, 'Thu'));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.byType(RoutineCard), findsOneWidget);
      expect(find.textContaining('Mon, Thu'), findsOneWidget);
    });

    testWidgets('the board ticks today and keeps the history', (tester) async {
      await start(tester);
      final id = await addRoutine(tester, 'Dishes');
      await act(tester, (c) => c.read(routineRepositoryProvider).complete(id, today.addDays(-1)));
      await tapIn(tester, find.bySemanticsLabel(RoutineCard.doneTodayLabel('Dishes')));
      expect((await completions(tester)).map((c) => c.date).toSet(), {today, today.addDays(-1)});
      expect(find.text('2 in a row · Done 2 times in 30 days'), findsOneWidget);
    });

    testWidgets('deleting a routine from its editor', (tester) async {
      await start(tester);
      await addRoutine(tester, 'Dishes');
      await tapIn(tester, find.text('Dishes'));
      await tapIn(tester, find.byTooltip('Delete'));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text(HouseholdPage.routinesEmpty), findsOneWidget);
    });
  });

  group('Daily page', () {
    testWidgets('no Household group until there are routines', (tester) async {
      await start(tester, location: '/daily');
      expect(find.byType(DailyPage), findsOneWidget);
      expect(find.byType(HouseholdRoutinesCard), findsNothing);
    });

    for (final width in [400.0, 1280.0]) {
      testWidgets('at ${width.toInt()}px: due routines tick off with one tap and back', (
        tester,
      ) async {
        // Tall enough that the whole Daily list is built.
        await start(tester, width: width, height: 4000, location: '/daily');
        final id = await addRoutine(tester, 'Dishes');
        // Monday only: not due on a Sunday.
        await addRoutine(tester, 'Trash', frequency: RoutineFrequency.weekly, days: [1]);
        final card = find.byType(HouseholdRoutinesCard);
        expect(card, findsOneWidget);
        expect(find.descendant(of: card, matching: find.text('Trash')), findsNothing);
        final tile = find.descendant(of: card, matching: find.byType(CheckboxListTile));
        expect(tile, findsOneWidget);
        await tapIn(tester, tile);
        expect((await completions(tester)).single.routineId, id);
        expect(tester.widget<CheckboxListTile>(tile).value, isTrue);
        await tapIn(tester, tile);
        expect(await completions(tester), isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Inventory', () {
    testWidgets('hidden until turned on in Settings', (tester) async {
      await start(tester, location: '/household');
      expect(find.text(HouseholdTab.inventory.label), findsNothing);
      routerOf(tester).go(inventoryListPath);
      await settle(tester);
      expect(find.text(HouseholdPage.inventoryOff), findsOneWidget);

      routerOf(tester).go('/settings');
      await settle(tester);
      final toggle = find.widgetWithText(SwitchListTile, OptionalSectionsCard.inventoryLabel);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      await tapIn(tester, toggle);
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

      routerOf(tester).go('/household');
      await settle(tester);
      await tapIn(tester, find.text(HouseholdTab.inventory.label));
      expect(routerOf(tester).state.uri.path, inventoryListPath);
      expect(find.text(HouseholdPage.inventoryEmpty), findsOneWidget);
    });

    for (final width in [400.0, 700.0, 1280.0, 1920.0]) {
      testWidgets('at ${width.toInt()}px: add an item with a receipt, by location', (tester) async {
        await start(tester, width: width, location: inventoryListPath);
        await turnOnInventory(tester);
        await tapIn(tester, find.widgetWithText(FilledButton, HouseholdPage.addInventoryLabel));
        await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
        expect(find.text(InventoryEditor.nameRequired), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextField, InventoryEditor.nameLabel),
          'Dishwasher',
        );
        await tester.enterText(
          find.widgetWithText(TextField, InventoryEditor.locationLabel),
          'Kitchen',
        );
        await tester.enterText(find.widgetWithText(TextField, InventoryEditor.priceLabel), 'abc');
        await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
        expect(find.text(InventoryEditor.badPrice), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextField, InventoryEditor.priceLabel),
          '899.99',
        );
        nextPick = (
          name: 'receipt.pdf',
          bytes: Uint8List.fromList([1, 2, 3]),
          mimeType: 'application/pdf',
        );
        await tapIn(tester, find.text(InventoryEditor.attachLabel));
        expect(find.text('receipt.pdf'), findsOneWidget);
        await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));

        expect(find.byType(InventoryTile), findsOneWidget);
        expect(find.text('Kitchen (1)'), findsOneWidget);
        expect(find.textContaining('\$899.99'), findsOneWidget);
        final item = (await tester.runAsync(() => db.select(db.inventoryItems).getSingle()))!;
        expect((item.priceCents, item.receiptName), (89999, 'receipt.pdf'));

        await tapIn(tester, find.text('Dishwasher'));
        expect(find.text(InventoryEditor.replaceLabel), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a warranty ending soon is marked and listed in the reminder center', (
      tester,
    ) async {
      await start(tester, location: inventoryListPath);
      await turnOnInventory(tester);
      await act(
        tester,
        (c) => c
            .read(inventoryRepositoryProvider)
            .add(
              InventoryItemsCompanion(
                name: const Value('Washer'),
                warrantyEnd: Value(today.addDays(12)),
              ),
            ),
      );
      await act(
        tester,
        (c) => c
            .read(inventoryRepositoryProvider)
            .add(
              InventoryItemsCompanion(
                name: const Value('Freezer'),
                warrantyEnd: Value(today.addDays(200)),
              ),
            ),
      );
      expect(find.textContaining('Warranty ends in 12 days'), findsOneWidget);
      expect(find.textContaining('Warranty ends in 200 days'), findsOneWidget);

      await tapIn(tester, find.byTooltip('Reminders'));
      final center = find.byType(ReminderCenter);
      expect(
        find.descendant(of: center, matching: find.text('Warranties ending (1)')),
        findsOneWidget,
      );
      expect(find.descendant(of: center, matching: find.text('Freezer')), findsNothing);
      await tapIn(tester, find.descendant(of: center, matching: find.text('Washer')));
      expect(find.byType(ReminderCenter), findsNothing);
      expect(routerOf(tester).state.uri.path, inventoryListPath);
    });

    testWidgets('no warranty list in the reminder center while the inventory is off', (
      tester,
    ) async {
      await start(tester, location: '/household');
      await act(
        tester,
        (c) => c
            .read(inventoryRepositoryProvider)
            .add(
              InventoryItemsCompanion(
                name: const Value('Washer'),
                warrantyEnd: Value(today.addDays(12)),
              ),
            ),
      );
      await tapIn(tester, find.byTooltip('Reminders'));
      expect(find.textContaining('Warranties ending'), findsNothing);
    });
  });
}
