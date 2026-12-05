import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/saved_text_field.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/week_days.dart';
import 'package:life_hub/features/weekly/weekly_page.dart';
import 'package:life_hub/features/weekly/weekly_side.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;
  final today = LocalDate.today();
  // The week on screen when the page opens (weeks start on Sunday).
  final days = CalendarLayout.weekDays(today, DateTime.sunday);
  // Two days of this week other than today, for moving things around.
  final a = days.firstWhere((d) => d != today);
  final b = days.lastWhere((d) => d != today && d != a);

  /// Runs one change through the app's providers, then lets the app catch up.
  Future<T> act<T>(
    WidgetTester tester,
    Future<T> Function(ProviderContainer c) change,
  ) async {
    final result = await tester.runAsync(
      () => change(
        ProviderScope.containerOf(tester.element(find.byType(WeeklyPage))),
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
    TaskPriority priority = TaskPriority.none,
    String? category,
  }) => act(
    tester,
    (c) => c
        .read(taskRepositoryProvider)
        .add(
          TasksCompanion(
            title: Value(title),
            dueDate: Value(due),
            status: Value(status),
            priority: Value(priority),
            category: Value(category),
          ),
        ),
  );

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 900,
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      location: '/weekly',
    );
  }

  Future<List<TaskRecord>> tasks(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.tasks).get()))!;

  Future<WeeklyPlanRecord?> plan(WidgetTester tester) =>
      tester.runAsync<WeeklyPlanRecord?>(
        () => db.select(db.weeklyPlans).getSingleOrNull(),
      );

  Finder column(LocalDate day) => find.byKey(ValueKey('week-day-$day'));

  test('the layout follows the page width', () {
    expect(WeeklyPage.layoutFor(400), WindowSize.compact);
    expect(WeeklyPage.layoutFor(700), WindowSize.medium);
    expect(WeeklyPage.layoutFor(1000), WindowSize.medium);
    expect(WeeklyPage.layoutFor(1600), WindowSize.expanded);
  });

  group('at each size', () {
    testWidgets('compact: a day-by-day list with the plan', (tester) async {
      await start(tester, width: TestWidths.compact);
      await addTask(tester, 'Water plants', a);
      expect(find.byType(WeekDayColumn), findsNothing);
      expect(find.byType(PrioritiesCard), findsOneWidget);
      expect(find.text(CalendarLayout.weekTitle(days)), findsOneWidget);
      // Every day is listed, with "Nothing planned" for empty ones.
      await tester.scrollUntilVisible(
        find.text(CalendarLayout.dayTitle(days.last)),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(WeekDayItems.nothingPlanned), findsWidgets);
      await tester.scrollUntilVisible(
        find.byType(ReflectionCard),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('compact: a day heading stays on top while its day scrolls', (
      tester,
    ) async {
      await start(tester, width: TestWidths.compact, height: 700);
      for (var i = 0; i < 12; i++) {
        await addTask(tester, 'Errand $i', days.first);
      }
      final heading = find.text(CalendarLayout.dayTitle(days.first));
      final list = find.byType(CustomScrollView);
      final top = tester.getTopLeft(list).dy;
      await tester.drag(list, const Offset(0, -500));
      await tester.pumpAndSettle();
      // Scrolled well into the first day: its heading is pinned at the top.
      expect(find.text('Errand 0').hitTestable(), findsNothing);
      final y = tester.getTopLeft(heading).dy;
      expect(y, greaterThanOrEqualTo(top));
      expect(y, lessThan(top + AppSizes.weekDayHeading));
    });

    testWidgets('medium: the days in two rows, the plan below', (tester) async {
      await start(tester, width: TestWidths.medium);
      expect(find.byType(WeekDayColumn), findsNWidgets(7));
      final first = tester.getTopLeft(column(days[0])).dy;
      expect(tester.getTopLeft(column(days[3])).dy, first);
      final second = tester.getTopLeft(column(days[4])).dy;
      expect(second, greaterThan(first));
      expect(tester.getTopLeft(column(days[6])).dy, second);
      expect(
        tester.getTopLeft(find.byType(PrioritiesCard)).dy,
        greaterThan(tester.getBottomLeft(column(days[6])).dy),
      );
      expect(tester.takeException(), isNull);
    });

    for (final width in [1600.0, 1920.0]) {
      testWidgets('${width}dp: seven columns with the plan beside them', (
        tester,
      ) async {
        await start(tester, width: width);
        await addTask(tester, 'Water plants', a);
        expect(find.byType(WeekDayColumn), findsNWidgets(7));
        final y = tester.getTopLeft(column(days[0])).dy;
        for (final d in days) {
          expect(tester.getTopLeft(column(d)).dy, y);
        }
        expect(
          tester.getTopLeft(find.byType(PrioritiesCard)).dx,
          greaterThan(tester.getTopRight(column(days.last)).dx),
        );
        expect(
          find.descendant(of: column(a), matching: find.text('Water plants')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('moving tasks', () {
    testWidgets('"Move to…" moves a task to another day (compact)', (
      tester,
    ) async {
      await start(tester, width: TestWidths.compact);
      await addTask(tester, 'Mow lawn', a);
      await tester.ensureVisible(find.text('Mow lawn'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(WeekTaskRow.moveTo));
      await tester.pumpAndSettle();
      await tester.tap(find.text(WeekTaskRow.moveToDay(b)));
      await tester.pumpAndSettle();
      final moved = (await tasks(tester)).single;
      expect(moved.dueDate, b);
      expect(moved.rolledFromDate, isNull);
      expect(find.text(WeeklyPage.moved(b)), findsOneWidget);
    });

    testWidgets('"Move to…" lists the other days of the week', (tester) async {
      await start(tester);
      await addTask(tester, 'Mow lawn', a);
      await tester.tap(find.byTooltip(WeekTaskRow.moveTo));
      await tester.pumpAndSettle();
      for (final d in days) {
        expect(
          find.text(WeekTaskRow.moveToDay(d)),
          d == a ? findsNothing : findsOneWidget,
        );
      }
      expect(find.text(WeekTaskRow.anotherDay), findsOneWidget);
    });

    testWidgets('dragging a task to another day moves it (medium)', (
      tester,
    ) async {
      await start(tester, width: TestWidths.medium);
      await addTask(tester, 'Mow lawn', a);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Mow lawn')),
        kind: PointerDeviceKind.touch,
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      await gesture.moveTo(tester.getCenter(column(b)));
      await tester.pump();
      await gesture.moveTo(tester.getCenter(column(b)) + const Offset(1, 1));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect((await tasks(tester)).single.dueDate, b);
      expect(find.text(WeeklyPage.moved(b)), findsOneWidget);
    });

    testWidgets('ticking a task in a day marks it done', (tester) async {
      await start(tester);
      await addTask(tester, 'Mow lawn', a);
      await tester.tap(
        find.descendant(of: column(a), matching: find.byType(Checkbox)),
      );
      await tester.pumpAndSettle();
      expect((await tasks(tester)).single.status, TaskStatus.completed);
    });
  });

  group('carry forward', () {
    testWidgets("moves last week's unfinished tasks to today, once", (
      tester,
    ) async {
      await start(tester);
      final lastWeek = days.first.addDays(-3);
      await addTask(tester, 'Call the plumber', lastWeek);
      await addTask(
        tester,
        'Paid rent',
        lastWeek,
        status: TaskStatus.completed,
      );
      expect(find.text(WeeklyPage.carryForward(1)), findsOneWidget);

      await tester.tap(find.text(WeeklyPage.carryForward(1)));
      await tester.pumpAndSettle();

      final all = await tasks(tester);
      expect(all, hasLength(2), reason: 'moved, not copied');
      final plumber = all.singleWhere((t) => t.title == 'Call the plumber');
      expect(plumber.dueDate, today);
      expect(plumber.rolledFromDate, lastWeek);
      final rent = all.singleWhere((t) => t.title == 'Paid rent');
      expect(rent.dueDate, lastWeek);
      expect(find.text(WeeklyPage.carried(1)), findsOneWidget);
      // Nothing is left to carry, so the button goes away.
      expect(find.textContaining('Carry forward'), findsNothing);
      expect(
        find.descendant(
          of: column(today),
          matching: find.text('Call the plumber'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a later week takes them on its first day', (tester) async {
      await start(tester);
      await addTask(tester, 'Clean garage', a);
      await tester.tap(find.byTooltip(WeeklyPage.nextWeek));
      await tester.pumpAndSettle();
      await tester.tap(find.text(WeeklyPage.carryForward(1)));
      await tester.pumpAndSettle();
      final t = (await tasks(tester)).single;
      expect(t.dueDate, days.first.addDays(7));
      expect(t.rolledFromDate, a);
    });
  });

  group('the plan', () {
    testWidgets('priorities save as they are typed and ticked', (tester) async {
      await start(tester);
      expect(find.text('No priorities set yet.'), findsWidgets);
      await tester.enterText(
        find.widgetWithText(TextField, PrioritiesCard.priorityLabel(0)),
        'Q4 report',
      );
      await tester.pump(SavedTextField.saveDelay);
      await tester.pumpAndSettle();
      expect((await plan(tester))!.topPriorities.first.title, 'Q4 report');
      expect((await plan(tester))!.weekStart, days.first);

      await tester.tap(
        find.bySemanticsLabel(PrioritiesCard.priorityLabel(0)).first,
      );
      await tester.pumpAndSettle();
      expect((await plan(tester))!.topPriorities.first.done, isTrue);
      expect(find.text('1 of 1 priority done'), findsWidgets);
    });

    testWidgets('the weekly reflection link opens a writer and saves', (
      tester,
    ) async {
      await start(tester);
      await tester.tap(find.text(ReflectionCard.write));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Good week overall.',
      );
      await tester.tap(find.text(ReflectionCard.save));
      await tester.pumpAndSettle();
      expect((await plan(tester))!.reflection, 'Good week overall.');
      expect(find.text(ReflectionCard.edit), findsOneWidget);
      expect(find.text('Good week overall.'), findsOneWidget);
    });

    testWidgets("planned vs completed counts the week's tasks", (tester) async {
      await start(tester);
      await addTask(tester, 'One', a, status: TaskStatus.completed);
      await addTask(tester, 'Two', b);
      expect(find.text(ReflectionCard.tasksText(1, 2)), findsOneWidget);
    });

    testWidgets("deadlines are this week's high-priority tasks", (
      tester,
    ) async {
      await start(tester);
      expect(find.text(DeadlinesCard.none), findsOneWidget);
      await addTask(tester, 'File taxes', b, priority: TaskPriority.high);
      await addTask(tester, 'Low thing', b, priority: TaskPriority.low);
      final card = find.byType(DeadlinesCard);
      expect(
        find.descendant(of: card, matching: find.text('File taxes')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Low thing')),
        findsNothing,
      );
    });

    testWidgets('errands come from the Errands category', (tester) async {
      await start(tester);
      final card = find.byType(ErrandsCard);
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(find.text(ErrandsCard.addCategory));
      await tester.pumpAndSettle();
      expect(find.text(ErrandsCard.none), findsOneWidget);
      final category = (await tester.runAsync(
        () => (db.select(
          db.categories,
        )..where((c) => c.name.equals('Errands'))).getSingle(),
      ))!;
      await addTask(tester, 'Pick up dry cleaning', b, category: category.id);
      await addTask(tester, 'Buy stamps', null, category: category.id);
      await addTask(tester, 'Not an errand', b);
      for (final (title, shown) in [
        ('Pick up dry cleaning', true),
        ('Buy stamps', true),
        ('Not an errand', false),
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(title)),
          shown ? findsOneWidget : findsNothing,
          reason: title,
        );
      }
    });

    testWidgets('meal and workout plans wait for their sections', (
      tester,
    ) async {
      await start(tester);
      expect(find.text(WeeklyComingLater.mealMessage), findsOneWidget);
      expect(find.text(WeeklyComingLater.workoutMessage), findsOneWidget);
    });
  });
}
