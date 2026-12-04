import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/quick_add.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.compact,
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(tester, width: width, database: db);
  }

  /// Opens Quick Add from the global + (the FAB on compact screens, the
  /// header's Add button otherwise).
  Future<void> openAdd(WidgetTester tester) async {
    final fab = find.byType(FloatingActionButton);
    await tester.tap(
      fab.evaluate().isNotEmpty
          ? fab
          : find.widgetWithText(FilledButton, 'Add').first,
    );
    await tester.pumpAndSettle();
  }

  Finder titleField() => find
      .descendant(of: find.byType(QuickAdd), matching: find.byType(TextField))
      .first;

  Finder inQuickAdd(Finder finder) =>
      find.descendant(of: find.byType(QuickAdd), matching: finder);

  Future<void> chooseType(WidgetTester tester, CaptureType type) async {
    await tester.tap(find.widgetWithText(ChoiceChip, type.label));
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
  }

  for (final (width, frame) in [
    (TestWidths.compact, BottomSheet),
    (TestWidths.medium, Dialog),
    (TestWidths.expanded, Dialog),
    (1920.0, Dialog),
  ]) {
    testWidgets(
      'at ${width}dp: + opens Quick Add as a ${frame == BottomSheet ? 'bottom sheet' : 'dialog'}; '
      'a title and one tap save a task for today',
      (tester) async {
        await start(tester, width: width);
        await openAdd(tester);
        expect(find.byType(QuickAdd), findsOneWidget);
        expect(
          find.ancestor(
            of: find.byType(QuickAdd),
            matching: find.byType(frame),
          ),
          findsOneWidget,
        );
        for (final type in CaptureType.values) {
          expect(find.widgetWithText(ChoiceChip, type.label), findsOneWidget);
        }
        expect(inQuickAdd(find.text('Today')), findsOneWidget);
        expect(inQuickAdd(find.text(QuickAdd.noTime)), findsOneWidget);

        await tester.enterText(titleField(), 'Call the plumber');
        await tapSave(tester);

        expect(find.byType(QuickAdd), findsNothing);
        expect(find.text('Task added'), findsOneWidget);
        final task = await db.select(db.tasks).getSingle();
        expect(
          (task.title, task.dueDate, task.dueTime),
          ('Call the plumber', LocalDate.today(), null),
        );
        expect(task.reminderMinutes, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Enter in the title saves too', (tester) async {
    await start(tester);
    await openAdd(tester);
    await tester.enterText(titleField(), 'Buy stamps');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await db.select(db.tasks).getSingle()).title, 'Buy stamps');
  });

  testWidgets('an empty title is explained and nothing is saved', (
    tester,
  ) async {
    await start(tester);
    await openAdd(tester);
    await tapSave(tester);
    expect(find.text(QuickAdd.titleRequired), findsOneWidget);
    expect(find.byType(QuickAdd), findsOneWidget);
    expect(await db.select(db.tasks).get(), isEmpty);
  });

  testWidgets('a task with no date', (tester) async {
    await start(tester);
    await openAdd(tester);
    await tester.tap(find.byTooltip('No date'));
    await tester.pumpAndSettle();
    expect(find.text(QuickAdd.noDate), findsOneWidget);
    await tester.enterText(titleField(), 'Someday');
    await tapSave(tester);
    expect((await db.select(db.tasks).getSingle()).dueDate, isNull);
  });

  testWidgets('an event is all day today', (tester) async {
    await start(tester, width: TestWidths.expanded);
    await openAdd(tester);
    await chooseType(tester, CaptureType.event);
    expect(find.text(QuickAdd.allDay), findsOneWidget);
    await tester.enterText(titleField(), 'Pay day');
    await tapSave(tester);
    expect(find.text('Event added'), findsOneWidget);
    final event = await db.select(db.calendarEvents).getSingle();
    expect(
      (event.title, event.startDate, event.allDay, event.startTime),
      ('Pay day', LocalDate.today(), true, null),
    );
  });

  testWidgets('a note keeps its details', (tester) async {
    await start(tester);
    await openAdd(tester);
    await chooseType(tester, CaptureType.note);
    await tester.enterText(titleField(), 'Gate code');
    await tester.enterText(
      find.widgetWithText(TextField, 'Details (optional)'),
      '4321',
    );
    await tapSave(tester);
    final note = await db.select(db.notes).getSingle();
    expect((note.title, note.content), ('Gate code', '4321'));
    expect(find.text('Note added'), findsOneWidget);
  });

  testWidgets('list items go to a To-do list made on first use', (
    tester,
  ) async {
    await start(tester);
    for (final item in ['Milk', 'Eggs']) {
      await openAdd(tester);
      await chooseType(tester, CaptureType.listItem);
      expect(
        find.text(
          item == 'Milk' ? 'To-do (new list)' : ListRepository.quickListName,
        ),
        findsOneWidget,
      );
      await tester.enterText(titleField(), item);
      await tapSave(tester);
    }
    final lists = await db.select(db.plannerLists).get();
    expect(lists.map((l) => l.name), ['To-do']);
    final items = await db.select(db.listItems).get();
    expect(items.map((i) => (i.name, i.listId)).toSet(), {
      ('Milk', lists.single.id),
      ('Eggs', lists.single.id),
    });
  });

  testWidgets('a reminder is a task for today that reminds at its time', (
    tester,
  ) async {
    await start(tester);
    await openAdd(tester);
    await chooseType(tester, CaptureType.reminder);
    await tester.enterText(titleField(), 'Take out the bins');
    await tapSave(tester);
    final task = await db.select(db.tasks).getSingle();
    expect(task.reminderMinutes, [0]);
    expect(task.dueDate, LocalDate.today());
    expect(find.text('Reminder added'), findsOneWidget);
  });

  testWidgets('closing with a title typed asks first', (tester) async {
    await start(tester);
    await openAdd(tester);
    await tester.enterText(titleField(), 'Half a thought');
    await tester.pump();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text(EditorFrame.discardTitle), findsOneWidget);

    await tester.tap(find.text(EditorFrame.keepEditing));
    await tester.pumpAndSettle();
    expect(find.byType(QuickAdd), findsOneWidget);
    expect(find.text('Half a thought'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(EditorFrame.discard));
    await tester.pumpAndSettle();
    expect(find.byType(QuickAdd), findsNothing);
    expect(await db.select(db.tasks).get(), isEmpty);
  });

  testWidgets('closing an empty Quick Add does not ask', (tester) async {
    await start(tester, width: TestWidths.medium);
    await openAdd(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(QuickAdd), findsNothing);
    expect(find.text(EditorFrame.discardTitle), findsNothing);
  });

  testWidgets('More details opens the full task editor with the title', (
    tester,
  ) async {
    await start(tester, width: TestWidths.expanded);
    await openAdd(tester);
    await tester.enterText(titleField(), 'Plan the party');
    await tester.tap(find.text(QuickAdd.moreDetails));
    await tester.pumpAndSettle();
    expect(find.byType(QuickAdd), findsNothing);
    expect(find.byType(TaskEditor), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Plan the party'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final task = await db.select(db.tasks).getSingle();
    expect((task.title, task.dueDate), ('Plan the party', LocalDate.today()));
    expect(find.text('Task added'), findsOneWidget);
  });
}
