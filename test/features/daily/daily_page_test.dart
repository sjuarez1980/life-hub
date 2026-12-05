import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/widgets/card_columns.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/daily/daily_page.dart';
import 'package:life_hub/features/daily/daily_sections.dart';
import 'package:life_hub/features/daily/daily_task_row.dart';
import 'package:life_hub/features/daily/day_schedule_view.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;
  final today = LocalDate.today();
  final yesterday = today.addDays(-1);
  final tomorrow = today.addDays(1);

  /// Runs one change through the app's providers, then lets the app catch up.
  Future<T> act<T>(
    WidgetTester tester,
    Future<T> Function(ProviderContainer c) change,
  ) async {
    final result = await tester.runAsync(
      () => change(
        ProviderScope.containerOf(tester.element(find.byType(DailyPage))),
      ),
    );
    await tester.pumpAndSettle();
    return result as T;
  }

  Future<String> addTask(
    WidgetTester tester,
    String title,
    LocalDate? due, {
    TaskStatus status = TaskStatus.notStarted,
    LocalDate? focus,
  }) => act(
    tester,
    (c) => c
        .read(taskRepositoryProvider)
        .add(
          TasksCompanion(
            title: Value(title),
            dueDate: Value(due),
            status: Value(status),
            focusDate: Value(focus),
          ),
        ),
  );

  Future<void> start(
    WidgetTester tester, {
    required double width,
    double height = 1000,
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      location: '/daily',
    );
  }

  Future<List<TaskRecord>> tasks(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.tasks).get()))!;

  Finder row(String id) => find.byKey(ValueKey('daily-task-$id'));

  Future<void> chooseFromMenu(
    WidgetTester tester,
    String id,
    String label,
  ) async {
    await tester.ensureVisible(row(id));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: row(id),
        matching: find.byTooltip(DailyTaskRow.actionsTooltip),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  test('the layout follows the page width', () {
    expect(DailyPage.layoutFor(400), WindowSize.compact);
    expect(DailyPage.layoutFor(700), WindowSize.medium);
    expect(DailyPage.layoutFor(1100), WindowSize.medium);
    expect(DailyPage.layoutFor(1660), WindowSize.expanded);
  });

  group('at each size', () {
    testWidgets('compact: one list, the schedule among the sections', (
      tester,
    ) async {
      await start(tester, width: TestWidths.compact, height: 800);
      await addTask(tester, 'Pay water bill', today);
      expect(find.text(DailyHeader.title(today, today)), findsOneWidget);
      expect(find.text('0 of 1 task done'), findsOneWidget);
      expect(find.byType(CardColumns), findsNothing);
      // Tasks get a menu instead of dragging.
      expect(find.byType(DraggableTask), findsNothing);
      await tester.scrollUntilVisible(
        find.byType(DayScheduleView),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.scrollUntilVisible(
        find.text(TomorrowRemindersCard.title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('medium: the schedule beside one column of sections', (
      tester,
    ) async {
      await start(tester, width: TestWidths.medium);
      await addTask(tester, 'Pay water bill', today);
      final schedule = tester.getRect(find.byType(DayScheduleView));
      final sections = tester.getRect(find.byKey(const Key('daily-sections')));
      expect(schedule.right, lessThan(sections.left));
      expect(find.byType(CardColumns), findsNothing);
      expect(find.byType(DraggableTask), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    for (final width in [1600.0, 1920.0]) {
      testWidgets('expanded at $width: schedule and two columns of sections', (
        tester,
      ) async {
        await start(tester, width: width);
        await addTask(tester, 'Pay water bill', today);
        expect(find.byType(CardColumns), findsOneWidget);
        final schedule = tester.getRect(find.byType(DayScheduleView));
        final sections = tester.getRect(
          find.byKey(const Key('daily-sections')),
        );
        expect(schedule.right, lessThan(sections.left));
        // Cards sit side by side.
        final focus = tester.getRect(find.text(DailySections.focus));
        final tasksCard = tester.getRect(find.text(DailySections.checklist));
        expect(focus.left, isNot(tasksCard.left));
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('the header counts what is done and steps through days', (
    tester,
  ) async {
    await start(tester, width: TestWidths.medium);
    expect(find.text('Nothing to do yet.'), findsOneWidget);
    await addTask(tester, 'Pay water bill', today);
    await addTask(tester, 'Stretch', today, status: TaskStatus.completed);
    await addTask(tester, 'Call the bank', yesterday, focus: today);
    await addTask(tester, 'Tomorrow thing', tomorrow);
    expect(find.text('1 of 3 tasks done'), findsOneWidget);
    expect(find.text(DailyHeader.today), findsNothing);

    await tester.tap(find.byTooltip(DailyHeader.nextDay));
    await tester.pumpAndSettle();
    expect(find.text(DailyHeader.title(tomorrow, today)), findsOneWidget);
    expect(find.text('0 of 1 task done'), findsOneWidget);
    await tester.tap(find.text(DailyHeader.today));
    await tester.pumpAndSettle();
    expect(find.text(DailyHeader.title(today, today)), findsOneWidget);
  });

  group('time blocking', () {
    testWidgets('dragging a task onto the schedule sets its time (medium)', (
      tester,
    ) async {
      await start(tester, width: TestWidths.medium, height: 1100);
      final id = await addTask(tester, 'Write report', today);
      // 1:00 PM's label sits on its hour line; drop a little below it.
      final schedule = tester.getRect(find.byType(DayScheduleView));
      final onePm = tester.getCenter(find.text('1:00 PM'));
      final target = Offset(schedule.center.dx, onePm.dy + 12);

      final gesture = await tester.startGesture(
        tester.getCenter(
          find.descendant(of: row(id), matching: find.text('Write report')),
        ),
        kind: PointerDeviceKind.touch,
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      await gesture.moveTo(target);
      await tester.pump();
      await gesture.moveTo(target + const Offset(1, 1));
      await tester.pump();
      expect(find.byKey(const Key('schedule-drop-slot')), findsOneWidget);
      await gesture.up();
      await tester.pumpAndSettle();

      final t = (await tasks(tester)).single;
      expect((t.dueDate, t.dueTime), (today, '13:00'));
      expect(find.text('Scheduled for 1:00 PM.'), findsOneWidget);
      expect(find.byKey(const Key('schedule-drop-slot')), findsNothing);
      // The block is on the schedule.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == 'Write report, 1:00 PM – 1:30 PM',
        ),
        findsOneWidget,
      );
    });

    testWidgets('compact: "Schedule…" asks for a time', (tester) async {
      await start(tester, width: TestWidths.compact, height: 800);
      final id = await addTask(tester, 'Write report', today);
      await chooseFromMenu(tester, id, DailyTaskRow.scheduleLabel);
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      final t = (await tasks(tester)).single;
      expect(t.dueDate, today);
      expect(t.dueTime, matches(RegExp(r'^\d\d:00$')));

      await chooseFromMenu(tester, id, DailyTaskRow.unscheduleLabel);
      expect((await tasks(tester)).single.dueTime, isNull);
      expect(find.text(DailyMessages.unscheduled), findsOneWidget);
    });

    testWidgets('the schedule follows the hours in settings', (tester) async {
      await start(tester, width: TestWidths.medium);
      expect(find.text('6:00 AM'), findsOneWidget);
      await act(
        tester,
        (c) => c.read(userSettingsRepositoryProvider).setDayHours(8, 18),
      );
      expect(find.text('6:00 AM'), findsNothing);
      expect(find.text('8:00 AM'), findsOneWidget);
      expect(find.text('5:00 PM'), findsOneWidget);
      expect(find.text('7:00 PM'), findsNothing);
    });
  });

  group('complete, defer and move', () {
    testWidgets('ticking a task updates the count', (tester) async {
      await start(tester, width: TestWidths.medium);
      final id = await addTask(tester, 'Pay water bill', today);
      await tester.tap(
        find.descendant(of: row(id), matching: find.byType(Checkbox)),
      );
      await tester.pumpAndSettle();
      expect((await tasks(tester)).single.status, TaskStatus.completed);
      expect(find.text('1 of 1 task done'), findsOneWidget);
    });

    testWidgets('deferring takes the task to tomorrow', (tester) async {
      await start(tester, width: 1600);
      final id = await addTask(tester, 'Clean garage', today);
      await chooseFromMenu(tester, id, DailyTaskRow.deferLabel);
      final t = (await tasks(tester)).single;
      expect((t.dueDate, t.rolledFromDate), (tomorrow, today));
      expect(find.text(DailyMessages.deferred), findsOneWidget);
      expect(row(id), findsNothing);
      expect(find.text('Nothing to do yet.'), findsOneWidget);
    });

    testWidgets('a task can go on and off the focus', (tester) async {
      await start(tester, width: TestWidths.medium);
      final id = await addTask(tester, 'Q4 report', today);
      await chooseFromMenu(tester, id, DailyTaskRow.addFocusLabel);
      expect((await tasks(tester)).single.focusDate, today);
      expect(find.text(DailySections.focusEmpty), findsNothing);
      await chooseFromMenu(tester, id, DailyTaskRow.removeFocusLabel);
      expect((await tasks(tester)).single.focusDate, isNull);
      expect(find.text(DailySections.focusEmpty), findsOneWidget);
    });
  });

  group('from yesterday', () {
    testWidgets('one tap moves a task to today', (tester) async {
      await start(tester, width: TestWidths.medium);
      await addTask(tester, 'Return library books', yesterday);
      expect(find.text(FromYesterdayCard.title), findsOneWidget);
      // One task: no "move all".
      expect(find.text(FromYesterdayCard.moveAll), findsNothing);
      await tester.tap(find.text(FromYesterdayCard.moveToday));
      await tester.pumpAndSettle();
      final all = await tasks(tester);
      expect(all, hasLength(1), reason: 'moved, not copied');
      expect(
        (all.single.dueDate, all.single.rolledFromDate),
        (today, yesterday),
      );
      expect(find.text(FromYesterdayCard.title), findsNothing);
    });

    testWidgets('"Move all to today" moves every open one', (tester) async {
      await start(tester, width: TestWidths.medium);
      await addTask(tester, 'Return library books', yesterday);
      await addTask(tester, 'Email the landlord', yesterday);
      await addTask(
        tester,
        'Done already',
        yesterday,
        status: TaskStatus.completed,
      );
      await tester.tap(find.text(FromYesterdayCard.moveAll));
      await tester.pumpAndSettle();
      final all = await tasks(tester);
      expect(all, hasLength(3));
      final byTitle = {for (final t in all) t.title: t.dueDate};
      expect(byTitle['Return library books'], today);
      expect(byTitle['Email the landlord'], today);
      expect(byTitle['Done already'], yesterday);
      expect(find.text(FromYesterdayCard.title), findsNothing);
      expect(find.text('0 of 2 tasks done'), findsOneWidget);
    });
  });

  testWidgets("tomorrow's reminders show on tomorrow's page", (tester) async {
    await start(tester, width: TestWidths.medium, height: 1400);
    expect(find.text(TomorrowRemindersCard.none), findsOneWidget);
    await tester.ensureVisible(
      find.widgetWithText(TextField, TomorrowRemindersCard.hint),
    );
    await tester.enterText(
      find.widgetWithText(TextField, TomorrowRemindersCard.hint),
      'Bring the permission slip',
    );
    await tester.tap(find.byTooltip(TomorrowRemindersCard.add));
    await tester.pumpAndSettle();
    expect(find.text('Bring the permission slip'), findsOneWidget);
    expect(find.text(RemindersForTodayCard.title), findsNothing);

    await tester.tap(find.byTooltip(DailyHeader.nextDay));
    await tester.pumpAndSettle();
    expect(find.text(RemindersForTodayCard.title), findsOneWidget);
    expect(find.text('Bring the permission slip'), findsOneWidget);
    expect(find.text(TomorrowRemindersCard.none), findsOneWidget);
  });
}
