import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/calendar/monthly/day_agenda.dart';
import 'package:life_hub/features/calendar/monthly/month_grid.dart';
import 'package:life_hub/features/calendar/monthly/monthly_page.dart';
import 'package:life_hub/features/calendar/monthly/week_and_agenda_views.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_sync_backend.dart';
import '../../../helpers/pump_app.dart';

Finder _inGrid(Finder f) => find.descendant(
  of: find.byWidgetPredicate((w) => w is MonthGrid || w is WeekView),
  matching: f,
);

void main() {
  late AppDatabase db;
  final today = LocalDate.today();
  // Days inside this month's grid, away from its edges.
  final d10 = LocalDate(today.year, today.month, 10);
  final d11 = LocalDate(today.year, today.month, 11);

  /// Runs one change through the app's providers, then lets the app catch up.
  Future<T> act<T>(
    WidgetTester tester,
    Future<T> Function(ProviderContainer c) change,
  ) async {
    final result = await tester.runAsync(
      () => change(
        ProviderScope.containerOf(tester.element(find.byType(MonthlyPage))),
      ),
    );
    await tester.pumpAndSettle();
    return result as T;
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 900,
    List<Future<Object?> Function(ProviderContainer c)> seed = const [],
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      location: '/monthly',
    );
    // One change at a time: each lets the app catch up before the next.
    for (final change in seed) {
      await act(tester, change);
    }
  }

  Future<String> category(WidgetTester tester, String name) async =>
      (await tester.runAsync(
        () => (db.select(
          db.categories,
        )..where((c) => c.name.equals(name))).getSingle(),
      ))!.id;

  Finder cell(LocalDate day) => _inGrid(
    find.bySemanticsLabel(
      RegExp(
        '^${RegExp.escape(CalendarLayout.dayTitle(day))}'
        r'(,|\n|$)',
      ),
    ),
  );

  Finder inGrid(Finder f) =>
      find.descendant(of: find.byType(MonthGrid), matching: f);

  group('at each size', () {
    for (final width in [
      TestWidths.compact,
      TestWidths.medium,
      TestWidths.expanded,
      1920.0,
    ]) {
      testWidgets('${width}dp: the month, today, and the day agenda', (
        tester,
      ) async {
        await start(
          tester,
          width: width,
          seed: [
            (c) => c
                .read(taskRepositoryProvider)
                .add(
                  TasksCompanion(
                    title: const Value('Water plants'),
                    dueDate: Value(d10),
                  ),
                ),
          ],
        );
        expect(find.text(CalendarLayout.monthTitle(today)), findsOneWidget);
        expect(find.byType(MonthGrid), findsOneWidget);
        expect(cell(today), findsOneWidget);
        final compact = width == TestWidths.compact;
        final panel = width >= TestWidths.expanded;
        // Compact shows dots; wider grids show labels.
        expect(
          inGrid(find.byType(OccurrenceLabel)),
          compact ? findsNothing : findsOneWidget,
        );
        expect(inGrid(find.byType(OccurrenceDot)), findsWidgets);
        // The selected day's agenda: below the grid on compact, in a panel
        // on wide windows, and nowhere on medium until a day is tapped.
        expect(
          find.byType(DayAgenda),
          compact || panel ? findsOneWidget : findsNothing,
        );

        await tester.tap(cell(d10));
        await tester.pumpAndSettle();
        expect(find.text(CalendarLayout.dayTitle(d10)), findsWidgets);
        final sheet = find.ancestor(
          of: find.byType(DayAgenda),
          matching: find.byType(BottomSheet),
        );
        expect(sheet, panel ? findsNothing : findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(DayAgenda).last,
            matching: find.text('Water plants'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a short window scrolls instead of overflowing', (
      tester,
    ) async {
      await start(tester, width: TestWidths.medium, height: 500);
      expect(tester.takeException(), isNull);
      await start(tester, width: TestWidths.compact, height: 560);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('previous, next and Today', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip(MonthlyPage.nextMonth));
    await tester.pumpAndSettle();
    final next = CalendarLayout.addMonths(today, 1);
    expect(find.text(CalendarLayout.monthTitle(next)), findsOneWidget);
    await tester.tap(find.byTooltip(MonthlyPage.previousMonth));
    await tester.tap(find.byTooltip(MonthlyPage.previousMonth));
    await tester.pumpAndSettle();
    expect(
      find.text(CalendarLayout.monthTitle(CalendarLayout.addMonths(today, -1))),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, MonthlyPage.today));
    await tester.pumpAndSettle();
    expect(find.text(CalendarLayout.monthTitle(today)), findsOneWidget);
  });

  testWidgets('month, week and agenda views', (tester) async {
    await start(
      tester,
      seed: [
        (c) => c
            .read(taskRepositoryProvider)
            .add(
              TasksCompanion(
                title: const Value('Water plants'),
                dueDate: Value(today),
              ),
            ),
      ],
    );
    await tester.tap(find.text(CalendarView.week.label));
    await tester.pumpAndSettle();
    expect(find.byType(WeekView), findsOneWidget);
    expect(find.byType(MonthGrid), findsNothing);
    expect(
      find.text(
        CalendarLayout.weekTitle(
          CalendarLayout.weekDays(today, DateTime.sunday),
        ),
      ),
      findsOneWidget,
    );
    expect(find.byTooltip(MonthlyPage.nextWeek), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(WeekView),
        matching: find.text('Water plants'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text(CalendarView.agenda.label));
    await tester.pumpAndSettle();
    expect(find.byType(AgendaList), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AgendaList),
        matching: find.text('Water plants'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an empty month says so in the agenda view', (tester) async {
    await start(tester);
    await tester.tap(find.text(CalendarView.agenda.label));
    await tester.pumpAndSettle();
    expect(find.text(AgendaList.empty(today)), findsOneWidget);
  });

  testWidgets('filters show only what matches; All shows everything', (
    tester,
  ) async {
    await start(tester, width: 1920);
    final work = await category(tester, 'Work');
    final family = await category(tester, 'Family');
    for (final (title, cat) in [('Standup', work), ('Recital', family)]) {
      await act(
        tester,
        (c) => c
            .read(eventRepositoryProvider)
            .add(
              CalendarEventsCompanion(
                title: Value(title),
                startDate: Value(d10),
                allDay: const Value(true),
                category: Value(cat),
              ),
            ),
      );
    }
    await act(
      tester,
      (c) => c
          .read(taskRepositoryProvider)
          .add(
            TasksCompanion(title: const Value('Stamps'), dueDate: Value(d10)),
          ),
    );
    Iterable<String> shown() => tester
        .widgetList<OccurrenceLabel>(inGrid(find.byType(OccurrenceLabel)))
        .map((l) => l.occurrence.title);
    expect(shown().toSet(), {'Standup', 'Recital', 'Stamps'});

    await tester.tap(
      find.widgetWithText(FilterChip, CalendarFilter.work.label),
    );
    await tester.pumpAndSettle();
    expect(shown().toSet(), {'Standup'});
    await tester.tap(
      find.widgetWithText(FilterChip, CalendarFilter.tasks.label),
    );
    await tester.pumpAndSettle();
    expect(shown().toSet(), {'Standup', 'Stamps'});
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, MonthlyPage.all))
          .selected,
      isFalse,
    );

    await tester.tap(find.widgetWithText(FilterChip, MonthlyPage.all));
    await tester.pumpAndSettle();
    expect(shown().toSet(), {'Standup', 'Recital', 'Stamps'});
    for (final f in CalendarFilter.values) {
      expect(find.widgetWithText(FilterChip, f.label), findsOneWidget);
    }
  });

  testWidgets('the week starts on the day chosen in settings', (tester) async {
    await start(tester);
    double x(String heading) => tester.getCenter(inGrid(find.text(heading))).dx;
    expect(x('SUN'), lessThan(x('MON')));
    await act(
      tester,
      (c) =>
          c.read(userSettingsRepositoryProvider).setWeekStart(WeekStart.monday),
    );
    expect(x('MON'), lessThan(x('SUN')));
    expect(x('SUN'), greaterThan(x('SAT')));
  });

  group('the day agenda', () {
    testWidgets('add buttons start on that day', (tester) async {
      await start(tester);
      await tester.tap(cell(d11));
      await tester.pumpAndSettle();
      expect(find.text(CalendarLayout.dayTitle(d11)), findsOneWidget);
      expect(find.text(DayAgenda.nothingPlanned), findsOneWidget);
      await tester.tap(find.text(DayAgenda.addEvent));
      await tester.pumpAndSettle();
      expect(find.byType(EventEditor), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(EventEditor),
          matching: find.text(EditorFormat.date(d11)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('overlapping events are flagged', (tester) async {
      await start(
        tester,
        seed: [
          for (final (title, from, to) in [
            ('Dentist', '09:00', '10:00'),
            ('Work call', '09:30', '10:30'),
          ])
            (c) => c
                .read(eventRepositoryProvider)
                .add(
                  CalendarEventsCompanion(
                    title: Value(title),
                    startDate: Value(today),
                    startTime: Value(from),
                    endTime: Value(to),
                  ),
                  defaultZone: 'America/Denver',
                ),
        ],
      );
      expect(find.textContaining('overlaps'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('tapping an item opens its editor', (tester) async {
      await start(
        tester,
        seed: [
          (c) => c
              .read(eventRepositoryProvider)
              .add(
                CalendarEventsCompanion(
                  title: const Value('Book club'),
                  startDate: Value(today),
                  allDay: const Value(true),
                ),
              ),
        ],
      );
      await tester.tap(
        find.descendant(
          of: find.byType(DayAgenda),
          matching: find.text('Book club'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EventEditor), findsOneWidget);
    });
  });

  group('drag and drop', () {
    Future<void> drag(WidgetTester tester, String title, LocalDate to) async {
      final from = inGrid(find.text(title)).first;
      final gesture = await tester.startGesture(
        tester.getCenter(from),
        kind: PointerDeviceKind.touch,
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      await gesture.moveTo(tester.getCenter(cell(to)));
      await tester.pump();
      await gesture.moveTo(tester.getCenter(cell(to)) + const Offset(1, 1));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
    }

    testWidgets('dragging a task moves its due date', (tester) async {
      await start(
        tester,
        seed: [
          (c) => c
              .read(taskRepositoryProvider)
              .add(
                TasksCompanion(
                  title: const Value('Water plants'),
                  dueDate: Value(d10),
                ),
              ),
        ],
      );
      await drag(tester, 'Water plants', d11);
      expect((await db.select(db.tasks).getSingle()).dueDate, d11);
      expect(find.text(MonthlyPage.moved(d11)), findsOneWidget);
    });

    testWidgets('dragging a repeating event asks which ones to move', (
      tester,
    ) async {
      await start(
        tester,
        width: TestWidths.medium,
        seed: [
          (c) => c
              .read(eventRepositoryProvider)
              .add(
                CalendarEventsCompanion(
                  title: const Value('Choir'),
                  startDate: Value(d10),
                  allDay: const Value(true),
                  recurrence: const Value('RRULE:FREQ=DAILY;COUNT=1'),
                ),
              ),
        ],
      );
      await drag(tester, 'Choir', d11);
      expect(find.text('Move a repeating event'), findsOneWidget);
      await tester.tap(find.text('This event'));
      await tester.pumpAndSettle();
      final moved = await (db.select(
        db.calendarEvents,
      )..where((e) => e.seriesId.isNotNull())).getSingle();
      expect((moved.title, moved.startDate), ('Choir', d11));
    });

    testWidgets('compact grids are not draggable', (tester) async {
      await start(
        tester,
        width: TestWidths.compact,
        seed: [
          (c) => c
              .read(taskRepositoryProvider)
              .add(
                TasksCompanion(
                  title: const Value('Water plants'),
                  dueDate: Value(d10),
                ),
              ),
        ],
      );
      expect(find.byType(DragTarget<Object>), findsNothing);
      expect(inGrid(find.byType(MovableOccurrence)), findsNothing);
    });
  });
}
