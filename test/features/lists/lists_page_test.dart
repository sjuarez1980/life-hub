import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/lists/list_detail.dart';
import 'package:life_hub/features/lists/list_dialogs.dart';
import 'package:life_hub/features/lists/lists_home.dart';
import 'package:life_hub/features/lists/lists_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  /// Lets database work started by the app finish, then the app catch up.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  /// Runs one change through the app's list repository.
  Future<T> act<T>(WidgetTester tester, Future<T> Function(ListRepository lists) change) async {
    final result = await tester.runAsync(
      () => change(
        ProviderScope.containerOf(tester.element(find.byType(ListsPage)))
            .read(listRepositoryProvider),
      ),
    );
    await settle(tester);
    return result as T;
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.compact,
    String location = '/lists',
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(tester, width: width, database: db, location: location);
    await settle(tester);
  }

  Future<List<ListItemRecord>> items(WidgetTester tester, String listId) async =>
      (await tester.runAsync(
        () =>
            (db.select(db.listItems)
                  ..where((i) => i.listId.equals(listId) & i.deleted.equals(false))
                  ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)]))
                .get(),
      ))!;

  Future<List<ListRecord>> allLists(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.plannerLists).get()))!;

  Finder tile(String id) => find.byKey(ValueKey('list-$id'));
  Finder addField() => find.byType(TextField).first;
  Finder shelf(ListShelf s) =>
      find.descendant(of: find.byType(SegmentedButton<ListShelf>), matching: find.text(s.label));

  Future<void> openMenu(WidgetTester tester, String item) async {
    await tester.tap(find.byTooltip(ListDetail.menuTooltip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item).last);
    await settle(tester);
  }

  Future<void> fastAdd(WidgetTester tester, String text) async {
    await tester.enterText(addField(), text);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await settle(tester);
  }

  group('layout', () {
    test('side by side only on expanded windows', () {
      expect(ListsPage.sideBySide(400), isFalse);
      expect(ListsPage.sideBySide(700), isFalse);
      expect(ListsPage.sideBySide(840), isTrue);
      expect(ListsPage.sideBySide(1920), isTrue);
    });

    testWidgets('the grocery list is there from the first visit, and only once', (tester) async {
      await start(tester);
      final lists = await allLists(tester);
      expect(lists, hasLength(1));
      final grocery = lists.single;
      expect((grocery.name, grocery.isActiveGrocery), (ListRepository.groceryListName, true));
      expect(find.text('Grocery'), findsOneWidget, reason: 'heading for its type');
      expect(find.textContaining(ListsHome.groceryNote), findsOneWidget);
      // Visiting again doesn't make another.
      await tester.tap(tile(grocery.id));
      await settle(tester);
      await tester.tap(find.byTooltip(ListDetail.backTooltip));
      await settle(tester);
      expect(await allLists(tester), hasLength(1));
    });

    testWidgets('compact: a list opens as its own screen; back returns', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.addList('Beach', type: ListType.packing));
      expect(find.text('Packing'), findsOneWidget);
      await tester.tap(tile(id));
      await settle(tester);
      expect(currentPath(tester), ListsPage.pathOf(id));
      expect(find.byType(ListsHome), findsNothing);
      await tester.tap(find.byTooltip(ListDetail.backTooltip));
      await settle(tester);
      expect(currentPath(tester), '/lists');
      expect(tester.takeException(), isNull);
    });

    testWidgets('medium: also one screen at a time', (tester) async {
      await start(tester, width: TestWidths.medium);
      final id = await act(tester, (l) => l.addList('Beach'));
      await tester.tap(tile(id));
      await settle(tester);
      expect(find.byType(ListsHome), findsNothing);
      expect(find.byType(ListDetail), findsOneWidget);
    });

    for (final width in [TestWidths.expanded, 1920.0]) {
      testWidgets('${width.round()}px wide: lists beside the open list', (tester) async {
        await start(tester, width: width);
        expect(find.text(ListsPage.pickOne), findsOneWidget);
        final id = await act(tester, (l) => l.addList('Beach'));
        await tester.tap(tile(id));
        await settle(tester);
        expect(find.byType(ListsHome), findsOneWidget);
        expect(find.byType(ListDetail), findsOneWidget);
        expect(find.byTooltip(ListDetail.backTooltip), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a narrow phone fits the shelf row and the list', (tester) async {
      await start(tester, width: 320);
      expect(find.byTooltip(ListsHome.newList), findsOneWidget);
      final id = await act(tester, (l) => l.activeGroceryList());
      await act(tester, (l) => l.quickAdd(id, '2 lb boneless skinless chicken thighs'));
      await tester.tap(tile(id));
      await settle(tester);
      expect(find.text('boneless skinless chicken thighs'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('list detail', () {
    testWidgets('Enter adds the item, empties the field and keeps it focused', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.activeGroceryList());
      await tester.tap(tile(id));
      await settle(tester);
      expect(find.text(ListDetail.empty), findsOneWidget);
      await tester.showKeyboard(addField());
      await fastAdd(tester, '2 lb chicken');
      await fastAdd(tester, 'Bananas');
      final field = tester.widget<TextField>(addField());
      expect(field.controller!.text, isEmpty);
      expect(field.focusNode!.hasFocus, isTrue, reason: 'ready for the next item');
      expect(
        [for (final i in await items(tester, id)) (i.name, i.quantity, i.unit, i.category)],
        [('chicken', '2', 'lb', 'Meat'), ('Bananas', null, null, 'Produce')],
      );
      // Grouped by aisle in store-walk order.
      final produce = tester.getTopLeft(find.text('Produce')).dy;
      final meat = tester.getTopLeft(find.text('Meat')).dy;
      expect(produce, lessThan(meat));
      expect(find.text('2 lb'), findsOneWidget);
    });

    testWidgets('checking off moves an item to Checked; clear checked removes it', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.addList('Errands', type: ListType.errands));
      await act(tester, (l) => l.addItem('Post office', listId: id));
      await act(tester, (l) => l.addItem('Bank', listId: id));
      await tester.tap(tile(id));
      await settle(tester);
      await tester.tap(find.byType(Checkbox).first);
      await settle(tester);
      expect(find.text(ListDetail.checkedHeading(1)), findsOneWidget);
      expect((await items(tester, id)).firstWhere((i) => i.name == 'Post office').checked, isTrue);
      await tester.tap(find.text(ListDetail.clearChecked));
      await settle(tester);
      expect((await items(tester, id)).map((i) => i.name), ['Bank']);
      expect(find.text(ListDetail.checkedHeading(1)), findsNothing);
    });

    testWidgets('dragging the handle reorders the items', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.addList('Chores'));
      for (final name in ['Dishes', 'Laundry', 'Vacuum']) {
        await act(tester, (l) => l.addItem(name, listId: id));
      }
      await tester.tap(tile(id));
      await settle(tester);
      final handles = find.byIcon(Icons.drag_handle);
      expect(handles, findsNWidgets(3));
      final from = tester.getCenter(handles.at(2));
      final to = tester.getCenter(handles.at(0));
      final gesture = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
      await tester.pump(kPressTimeout);
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(from, to - const Offset(0, 20), i / 10)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await settle(tester);
      expect((await items(tester, id)).map((i) => i.name), ['Vacuum', 'Dishes', 'Laundry']);
    });

    testWidgets('group by category can be turned off and on', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.activeGroceryList());
      await act(tester, (l) => l.quickAdd(id, 'Milk'));
      await tester.tap(tile(id));
      await settle(tester);
      TextStyle? dairyStyle() => tester.widget<Text>(find.text('Dairy')).style;
      final text = Theme.of(tester.element(find.text('Milk'))).textTheme;
      expect(dairyStyle()?.fontSize, text.titleSmall?.fontSize, reason: 'a heading at first');
      await openMenu(tester, ListDetail.groupByCategory);
      expect(dairyStyle()?.fontSize, text.bodySmall?.fontSize, reason: 'now a detail on the item');
      await openMenu(tester, ListDetail.groupByCategory);
      expect(dairyStyle()?.fontSize, text.titleSmall?.fontSize);
    });

    testWidgets('the item editor changes the aisle and other fields', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.activeGroceryList());
      await act(tester, (l) => l.quickAdd(id, 'Candles'));
      await tester.tap(tile(id));
      await settle(tester);
      expect(find.text('Other'), findsOneWidget);
      await tester.tap(find.text('Candles'));
      await settle(tester);
      expect(find.text(ListItemEditor.title), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Household'));
      await tester.enterText(find.widgetWithText(TextField, ListItemEditor.quantityLabel), '2');
      await tester.tap(find.text('High'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await settle(tester);
      final item = (await items(tester, id)).single;
      expect((item.category, item.quantity, item.priority), ('Household', '2', TaskPriority.high));
      expect(find.text('Household'), findsOneWidget, reason: 'now under its aisle');
      expect(find.text('Other'), findsNothing);
    });

    testWidgets('the item editor deletes an item', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.addList('Chores'));
      await act(tester, (l) => l.addItem('Gutters', listId: id));
      await tester.tap(tile(id));
      await settle(tester);
      await tester.tap(find.text('Gutters'));
      await settle(tester);
      await tester.tap(find.text(ListItemEditor.delete));
      await settle(tester);
      expect(await items(tester, id), isEmpty);
    });
  });

  group('lists, templates and the archive', () {
    testWidgets('new list: name and type, then it opens', (tester) async {
      await start(tester);
      await tester.tap(find.byTooltip(ListsHome.newList));
      await settle(tester);
      await tester.enterText(find.widgetWithText(TextField, NewListDialog.nameLabel), 'Beach');
      await tester.tap(find.text(ListType.todo.label).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(ListType.packing.label).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(NewListDialog.create));
      await settle(tester);
      final made = (await allLists(tester)).firstWhere((l) => l.name == 'Beach');
      expect(made.listType, ListType.packing);
      expect(currentPath(tester), ListsPage.pathOf(made.id));
    });

    testWidgets('save as template, then start a new list from it', (tester) async {
      await start(tester, width: TestWidths.expanded);
      final id = await act(tester, (l) => l.addList('Beach trip', type: ListType.packing));
      await act(tester, (l) => l.addItem('Towels', listId: id));
      await tester.tap(tile(id));
      await settle(tester);
      await openMenu(tester, ListDetail.saveAsTemplate);
      await tester.enterText(
        find.widgetWithText(TextField, NewListDialog.nameLabel),
        'Beach packing',
      );
      await tester.tap(find.text('Save'));
      await settle(tester);
      await tester.tap(shelf(ListShelf.templates));
      await settle(tester);
      Finder onHome(String text) =>
          find.descendant(of: find.byType(ListsHome), matching: find.text(text));
      expect(onHome('Beach packing'), findsOneWidget);
      expect(onHome('Beach trip'), findsNothing);

      // Start one from the new-list dialog.
      await tester.tap(shelf(ListShelf.lists));
      await settle(tester);
      await tester.tap(find.byTooltip(ListsHome.newList));
      await settle(tester);
      await tester.tap(find.text(NewListDialog.blank));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beach packing').last);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, NewListDialog.nameLabel))
            .controller!
            .text,
        'Beach packing',
      );
      await tester.tap(find.text(NewListDialog.create));
      await settle(tester);
      final started = (await allLists(tester))
          .firstWhere((l) => l.name == 'Beach packing' && !l.isTemplate);
      expect((started.listType, started.isTemplate), (ListType.packing, false));
      expect((await items(tester, started.id)).map((i) => i.name), ['Towels']);
    });

    testWidgets('a template opens with a button to start a list', (tester) async {
      await start(tester);
      final t = await act(tester, (l) => l.addList('Camping', template: true));
      await act(tester, (l) => l.addItem('Tent', listId: t));
      await tester.tap(shelf(ListShelf.templates));
      await settle(tester);
      await tester.tap(tile(t));
      await settle(tester);
      expect(find.text(ListDetail.templateNote), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, ListDetail.startList));
      await settle(tester);
      final started = (await allLists(tester))
          .firstWhere((l) => !l.isTemplate && l.name == 'Camping');
      expect(currentPath(tester), ListsPage.pathOf(started.id));
      expect((await items(tester, started.id)).map((i) => i.name), ['Tent']);
    });

    testWidgets('duplicate opens the copy', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.addList('Hardware'));
      await act(tester, (l) => l.addItem('Nails', listId: id));
      await tester.tap(tile(id));
      await settle(tester);
      await openMenu(tester, ListDetail.duplicate);
      final copy = (await allLists(tester)).firstWhere((l) => l.name == 'Hardware (copy)');
      expect(currentPath(tester), ListsPage.pathOf(copy.id));
      expect(find.text('Nails'), findsOneWidget);
    });

    testWidgets('archive sends a list to the archive; the grocery list has no archive or delete', (
      tester,
    ) async {
      await start(tester);
      final id = await act(tester, (l) => l.addList('Moving boxes'));
      await tester.tap(tile(id));
      await settle(tester);
      await openMenu(tester, ListDetail.archive);
      expect(currentPath(tester), '/lists');
      expect(find.text('Moving boxes'), findsNothing);
      await tester.tap(shelf(ListShelf.archived));
      await settle(tester);
      expect(find.text('Moving boxes'), findsOneWidget);

      await tester.tap(shelf(ListShelf.lists));
      await settle(tester);
      final grocery = await act(tester, (l) => l.activeGroceryList());
      await tester.tap(tile(grocery));
      await settle(tester);
      await tester.tap(find.byTooltip(ListDetail.menuTooltip));
      await tester.pumpAndSettle();
      expect(find.text(ListDetail.archive), findsNothing);
      expect(find.text(ListDetail.delete), findsNothing);
      expect(find.text(ListDetail.duplicate), findsOneWidget);
    });

    testWidgets('delete asks first, then removes the list', (tester) async {
      await start(tester);
      final id = await act(tester, (l) => l.addList('Old'));
      await tester.tap(tile(id));
      await settle(tester);
      await openMenu(tester, ListDetail.delete);
      expect(find.text(ListDetail.deleteTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await settle(tester);
      expect(currentPath(tester), '/lists');
      expect((await allLists(tester)).where((l) => l.name == 'Old'), isEmpty);
    });

    testWidgets('empty shelves say so kindly', (tester) async {
      await start(tester);
      await tester.tap(shelf(ListShelf.templates));
      await settle(tester);
      expect(find.text(ListsHome.noTemplates), findsOneWidget);
      await tester.tap(shelf(ListShelf.archived));
      await settle(tester);
      expect(find.text(ListsHome.noArchived), findsOneWidget);
    });
  });
}
