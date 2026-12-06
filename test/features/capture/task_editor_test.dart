import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 900,
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(tester, width: width, height: height, database: db);
  }

  /// Opens the editor from inside the app; the future completes with what
  /// it closed with.
  Future<String?> open(
    WidgetTester tester, {
    TaskRecord? task,
    LocalDate? due,
  }) {
    final context = tester.element(find.byType(Navigator).first);
    final result = showTaskEditor(context, task: task, due: due);
    return result;
  }

  Finder inEditor(Finder finder) =>
      find.descendant(of: find.byType(TaskEditor), matching: finder);

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) =>
      tapIn(tester, find.widgetWithText(FilledButton, 'Save'));

  Finder field(String label) => inEditor(find.widgetWithText(TextField, label));

  /// Picks [date] in the date picker's text entry mode.
  Future<void> pickDate(
    WidgetTester tester,
    String label,
    LocalDate date,
  ) async {
    await tapIn(tester, inEditor(find.widgetWithText(ListTile, label)));
    await tester.tap(find.byTooltip('Switch to input'));
    await tester.pumpAndSettle();
    final text =
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/${date.year}';
    await tester.enterText(find.byType(TextField).last, text);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  /// Picks a morning time in the time picker's text entry mode.
  Future<void> pickTime(
    WidgetTester tester,
    String label,
    int hour,
    int minute,
  ) async {
    await tapIn(tester, inEditor(find.widgetWithText(ListTile, label)));
    await tester.tap(find.byTooltip('Switch to text input mode'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '$hour');
    await tester.enterText(fields.at(1), minute.toString().padLeft(2, '0'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  for (final (width, frame) in [
    (TestWidths.compact, BottomSheet),
    (TestWidths.medium, Dialog),
    (TestWidths.expanded, Dialog),
    (1920.0, Dialog),
  ]) {
    testWidgets(
      'at ${width}dp: opens as a ${frame == BottomSheet ? 'full-height sheet' : 'dialog'}; '
      'a title alone saves a task',
      (tester) async {
        await start(tester, width: width);
        final result = open(tester);
        await tester.pumpAndSettle();
        expect(find.text(TaskEditor.newTitle), findsOneWidget);
        final frameFinder = find.ancestor(
          of: find.byType(TaskEditor),
          matching: find.byType(frame),
        );
        expect(frameFinder, findsOneWidget);
        if (frame == BottomSheet) {
          // Full height: the sheet fills the window below the safe area.
          expect(tester.getSize(frameFinder).height, greaterThan(800));
        } else {
          expect(
            tester.getSize(find.byType(TaskEditor)).width,
            lessThanOrEqualTo(560),
          );
        }

        await tester.enterText(field('Title'), '  Water the plants ');
        await save(tester);
        expect(find.byType(TaskEditor), findsNothing);
        final task = await db.select(db.tasks).getSingle();
        expect(await result, task.id);
        expect(
          (
            task.title,
            task.dueDate,
            task.dueTime,
            task.priority,
            task.status,
            task.recurrence,
          ),
          (
            'Water the plants',
            null,
            null,
            TaskPriority.none,
            TaskStatus.notStarted,
            null,
          ),
        );
        expect(task.tags, isEmpty);
        expect(task.reminderMinutes, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('every field is saved', (tester) async {
    await start(tester, height: 1400);
    final today = LocalDate.today();
    final due = today.addDays(3);
    final result = open(tester);
    await tester.pumpAndSettle();

    await tester.enterText(field('Title'), 'Renew passport');
    await pickDate(tester, 'Due date', due);
    expect(
      inEditor(find.text(due.toString())),
      findsNothing,
      reason: 'shown friendly',
    );
    await pickTime(tester, 'Due time', 9, 30);

    await tapIn(tester, inEditor(find.widgetWithText(ListTile, 'Repeats')));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Weekdays'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tapIn(tester, inEditor(find.widgetWithText(ListTile, 'Reminder')));
    await tester.tap(find.text('15 minutes before'));
    await tester.pumpAndSettle();

    await tapIn(tester, inEditor(find.text("On today's focus")));
    await tapIn(tester, inEditor(find.text('High')));

    await tapIn(
      tester,
      inEditor(find.byType(DropdownButtonFormField<TaskStatus>)),
    );
    await tester.tap(find.text('In progress').last);
    await tester.pumpAndSettle();

    await tapIn(tester, inEditor(find.widgetWithText(ChoiceChip, 'Work')));

    await tapIn(tester, inEditor(find.text('New tag')));
    await tester.enterText(field('Tag name'), 'Travel');
    await tapIn(tester, find.byTooltip('Add tag'));
    expect(inEditor(find.widgetWithText(FilterChip, 'Travel')), findsOneWidget);

    await tapIn(
      tester,
      inEditor(find.byType(DropdownButtonFormField<String?>)),
    );
    await tester.tap(find.text('Personal').last);
    await tester.pumpAndSettle();

    await tester.enterText(field('Estimated time'), '45');
    await tester.enterText(field('Notes'), 'Photos first');
    await save(tester);

    final task = await db.select(db.tasks).getSingle();
    expect(await result, task.id);
    final work = await (db.select(
      db.categories,
    )..where((c) => c.name.equals('Work'))).getSingle();
    final tag = await db.select(db.taskTags).getSingle();
    expect(tag.name, 'Travel');
    expect(
      (
        task.title,
        task.dueDate,
        task.dueTime,
        task.recurrence,
        task.focusDate,
        task.priority,
        task.status,
        task.category,
        task.section,
        task.estimatedMinutes,
        task.notes,
      ),
      (
        'Renew passport',
        due,
        '09:30',
        'RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR',
        today,
        TaskPriority.high,
        TaskStatus.inProgress,
        work.id,
        'personal',
        45,
        'Photos first',
      ),
    );
    expect(task.tags, [tag.id]);
    expect(task.reminderMinutes, [15]);
  });

  testWidgets('a tag with the same name as an existing one is reused', (
    tester,
  ) async {
    await start(tester, height: 1400);
    unawaited(open(tester));
    await tester.pumpAndSettle();
    for (final name in ['Errands', 'errands']) {
      await tapIn(tester, inEditor(find.text('New tag')));
      await tester.enterText(field('Tag name'), name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }
    expect(await db.select(db.taskTags).get(), hasLength(1));
    expect(
      inEditor(find.widgetWithText(FilterChip, 'Errands')),
      findsOneWidget,
    );
  });

  group('validation', () {
    testWidgets('a title is required', (tester) async {
      await start(tester);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      await save(tester);
      expect(find.text(TaskEditor.titleRequired), findsOneWidget);
      expect(find.byType(TaskEditor), findsOneWidget);
      expect(await db.select(db.tasks).get(), isEmpty);
    });

    testWidgets('the estimate must be whole minutes', (tester) async {
      await start(tester);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      await tester.enterText(field('Title'), 'Paint the fence');
      await tester.enterText(field('Estimated time'), 'an hour');
      await save(tester);
      expect(find.text('Enter whole minutes, such as 30.'), findsOneWidget);
      expect(await db.select(db.tasks).get(), isEmpty);
    });

    testWidgets('a repeating task needs a due date', (tester) async {
      await start(tester, height: 1400);
      unawaited(open(tester, due: LocalDate.today()));
      await tester.pumpAndSettle();
      await tester.enterText(field('Title'), 'Stretch');
      await tapIn(tester, inEditor(find.widgetWithText(ListTile, 'Repeats')));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Daily'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tapIn(tester, find.byTooltip('Clear Due date'));
      await save(tester);
      expect(find.text(TaskEditor.repeatNeedsDate), findsOneWidget);
      expect(await db.select(db.tasks).get(), isEmpty);
    });

    testWidgets('the due time waits for a due date', (tester) async {
      await start(tester);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      final time = tester.widget<ListTile>(
        inEditor(find.widgetWithText(ListTile, 'Due time')),
      );
      expect(time.enabled, isFalse);
    });
  });

  testWidgets('editing a task changes it and can complete it', (tester) async {
    await start(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Navigator).first),
    );
    final repo = container.read(taskRepositoryProvider);
    final id = (await tester.runAsync(
      () => repo.add(
        TasksCompanion(
          title: const Value('Old title'),
          dueDate: Value(LocalDate.today()),
        ),
      ),
    ))!;
    // Let the app's live queries catch up before reading outside them.
    await tester.pumpAndSettle();
    final task = (await tester.runAsync(() => repo.find(id)))!;
    final result = open(tester, task: task);
    await tester.pumpAndSettle();
    expect(find.text(TaskEditor.editTitle), findsOneWidget);
    expect(field('Old title'), findsOneWidget);

    await tester.enterText(field('Title'), 'New title');
    await tapIn(
      tester,
      inEditor(find.byType(DropdownButtonFormField<TaskStatus>)),
    );
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    await save(tester);

    expect(await result, task.id);
    final saved = (await tester.runAsync(
      () => db.select(db.tasks).getSingle(),
    ))!;
    expect((saved.title, saved.status), ('New title', TaskStatus.completed));
    expect(saved.completedAt, isNotNull);
    expect(saved.dueDate, LocalDate.today());
  });

  group('unsaved changes', () {
    testWidgets('closing after a change asks; Keep editing keeps it', (
      tester,
    ) async {
      await start(tester, width: TestWidths.compact);
      final result = open(tester);
      await tester.pumpAndSettle();
      await tester.enterText(field('Title'), 'Half done');
      await tester.pump();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text(EditorFrame.discardTitle), findsOneWidget);
      await tester.tap(find.text(EditorFrame.keepEditing));
      await tester.pumpAndSettle();
      expect(field('Half done'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(EditorFrame.discard));
      await tester.pumpAndSettle();
      expect(find.byType(TaskEditor), findsNothing);
      expect(await result, isNull);
      expect(await db.select(db.tasks).get(), isEmpty);
    });

    testWidgets('the back button asks too', (tester) async {
      await start(tester, width: TestWidths.medium);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      await tester.enterText(field('Title'), 'Half done');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(EditorFrame.discardTitle), findsOneWidget);
    });

    testWidgets('closing with no change does not ask', (tester) async {
      await start(tester, width: TestWidths.medium);
      final result = open(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text(EditorFrame.discardTitle), findsNothing);
      expect(find.byType(TaskEditor), findsNothing);
      expect(await result, isNull);
    });
  });

  group('delete', () {
    Future<TaskRecord> seed(WidgetTester tester, {String? recurrence}) async {
      final repo = ProviderScope.containerOf(
        tester.element(find.byType(Navigator).first),
      ).read(taskRepositoryProvider);
      final id = (await tester.runAsync(
        () => repo.add(
          TasksCompanion(
            title: const Value('Water plants'),
            dueDate: Value(LocalDate.today()),
            recurrence: Value(recurrence),
          ),
        ),
      ))!;
      await tester.pumpAndSettle();
      return (await tester.runAsync(() => repo.find(id)))!;
    }

    testWidgets('a new task has no Delete button', (tester) async {
      await start(tester);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      expect(find.byTooltip(EditorFrame.deleteLabel), findsNothing);
    });

    for (final width in [TestWidths.compact, TestWidths.expanded]) {
      testWidgets('asks, then deletes the task at ${width}dp', (tester) async {
        await start(tester, width: width);
        final task = await seed(tester);
        final result = open(tester, task: task);
        await tester.pumpAndSettle();

        await tapIn(tester, find.byTooltip(EditorFrame.deleteLabel));
        expect(find.text(TaskEditor.deleteTitle), findsOneWidget);
        expect(find.text(TaskEditor.deleteMessage), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.byType(TaskEditor), findsOneWidget);
        expect(await db.select(db.tasks).get(), hasLength(1));

        await tapIn(tester, find.byTooltip(EditorFrame.deleteLabel));
        await tester.tap(
          find.widgetWithText(FilledButton, EditorFrame.deleteLabel),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TaskEditor), findsNothing);
        expect(await result, isNull);
        expect(await db.select(db.tasks).get(), isEmpty);
      });
    }

    testWidgets('a repeating task warns that future repeats go too', (
      tester,
    ) async {
      await start(tester);
      final task = await seed(tester, recurrence: 'RRULE:FREQ=WEEKLY');
      unawaited(open(tester, task: task));
      await tester.pumpAndSettle();
      await tapIn(tester, find.byTooltip(EditorFrame.deleteLabel));
      expect(find.text(TaskEditor.deleteRepeatingMessage), findsOneWidget);
    });
  });
}
