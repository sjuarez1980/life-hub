import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_items.dart';
import 'package:life_hub/features/calendar/monthly/month_grid.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/month_fixtures.dart';

void main() {
  final selected = <LocalDate>[];
  final moves = <(String, LocalDate)>[];

  Future<void> pumpGrid(
    WidgetTester tester, {
    double width = 900,
    double rowHeight = 110,
    int weekStart = DateTime.sunday,
    bool dotsOnly = false,
    bool movable = true,
  }) async {
    selected.clear();
    moves.clear();
    tester.view.physicalSize = Size(width, rowHeight * 6 + 120);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: MonthGrid(
              month: MonthFixtures.month,
              weekStart: weekStart,
              today: MonthFixtures.today,
              selected: LocalDate(2026, 12, 9),
              occurrences: MonthFixtures.occurrences(),
              categoryOf: MonthFixtures.categoryOf,
              rowHeight: rowHeight,
              dotsOnly: dotsOnly,
              onSelect: selected.add,
              onMove: movable ? (o, day) => moves.add((o.title, day)) : null,
            ),
          ),
        ),
      ),
    );
  }

  Finder cell(String label) => find.bySemanticsLabel(
    RegExp(
      '^${RegExp.escape(label)}'
      r'(,|\n|$)',
    ),
  );

  Finder labelsIn(String day) =>
      find.descendant(of: cell(day), matching: find.byType(OccurrenceLabel));

  group('week start', () {
    for (final (start, first, last) in [
      (DateTime.sunday, 'SUN', 'SAT'),
      (DateTime.monday, 'MON', 'SUN'),
      (DateTime.saturday, 'SAT', 'FRI'),
    ]) {
      testWidgets(
        'starting on $first: headings run $first to $last and the grid follows',
        (tester) async {
          await pumpGrid(tester, weekStart: start);
          final headings = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
          final xs = {
            for (final h in headings) h: tester.getCenter(find.text(h)).dx,
          };
          final ordered = [...headings]
            ..sort((a, b) => xs[a]!.compareTo(xs[b]!));
          expect((ordered.first, ordered.last), (first, last));
          // The 1st (a Tuesday) sits under TUE whatever the start.
          expect(
            tester.getCenter(cell('Tuesday, December 1')).dx,
            moreOrLessEquals(xs['TUE']!, epsilon: 1),
          );
        },
      );
    }
  });

  testWidgets('today is circled and outside days are dimmed', (tester) async {
    await pumpGrid(tester);
    expect(cell('Friday, December 4, today'), findsOneWidget);
    final muted = PlannerColors.of(tester.element(find.byType(MonthGrid)))
        .mutedText;
    final nov29 = tester.widget<Text>(
      find.descendant(
        of: cell('Sunday, November 29'),
        matching: find.text('29'),
      ),
    );
    expect(nov29.style?.color, muted);
    final dec1 = tester.widget<Text>(
      find.descendant(
        of: cell('Tuesday, December 1'),
        matching: find.text('1'),
      ),
    );
    expect(dec1.style?.color, isNot(muted));
    final early = tester.widget<OccurrenceLabel>(
      labelsIn('Monday, November 30'),
    );
    expect(early.dimmed, isTrue);
  });

  group('overflow', () {
    testWidgets(
      'a busy day shows three items then "+2 more" when there is room',
      (tester) async {
        await pumpGrid(tester, rowHeight: 140);
        expect(labelsIn('Friday, December 4'), findsNWidgets(3));
        expect(find.text(MonthGrid.more(2)), findsOneWidget);
        expect(cell('Friday, December 4, today, 5 items'), findsOneWidget);
        expect(labelsIn('Saturday, December 5'), findsOneWidget);
      },
    );

    testWidgets('a short row fits fewer and says how many more', (
      tester,
    ) async {
      await pumpGrid(tester, rowHeight: 72);
      final shown = labelsIn('Friday, December 4').evaluate().length;
      expect(shown, lessThan(3));
      expect(find.text(MonthGrid.more(5 - shown)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dots only: up to three dots and "+2"', (tester) async {
      await pumpGrid(
        tester,
        width: 380,
        rowHeight: 52,
        dotsOnly: true,
        movable: false,
      );
      expect(find.byType(OccurrenceLabel), findsNothing);
      expect(
        find.descendant(
          of: cell('Friday, December 4'),
          matching: find.byType(OccurrenceDot),
        ),
        findsNWidgets(3),
      );
      expect(
        find.descendant(
          of: cell('Friday, December 4'),
          matching: find.text('+2'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('long titles are cut to fit, never overflowing', (tester) async {
    await pumpGrid(tester, width: 620, rowHeight: 90);
    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(
      find.descendant(
        of: labelsIn('Saturday, December 12'),
        matching: find.byType(Text),
      ),
    );
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('tapping a day selects it', (tester) async {
    await pumpGrid(tester);
    await tester.tap(cell('Thursday, December 17'));
    expect(selected, [LocalDate(2026, 12, 17)]);
  });

  group('drag and drop', () {
    Future<void> longPressDrag(
      WidgetTester tester,
      Finder from,
      Finder to,
    ) async {
      final gesture = await tester.startGesture(
        tester.getCenter(from),
        kind: PointerDeviceKind.touch,
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      await gesture.moveTo(tester.getCenter(to));
      await tester.pump();
      await gesture.moveTo(tester.getCenter(to) + const Offset(1, 1));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
    }

    testWidgets('a long press drags an item to another day', (tester) async {
      await pumpGrid(tester);
      await longPressDrag(
        tester,
        find.descendant(
          of: cell('Wednesday, December 9'),
          matching: find.text('Call Mom'),
        ),
        cell('Thursday, December 10'),
      );
      expect(moves, [('Call Mom', LocalDate(2026, 12, 10))]);
    });

    testWidgets(
      'holidays stay put, and dropping on the same day does nothing',
      (tester) async {
        await pumpGrid(tester, rowHeight: 140);
        await longPressDrag(
          tester,
          find.text('Christmas Day'),
          cell('Saturday, December 26'),
        );
        await longPressDrag(
          tester,
          find.descendant(
            of: cell('Wednesday, December 9'),
            matching: find.text('Call Mom'),
          ),
          cell('Wednesday, December 9'),
        );
        expect(moves, isEmpty);
      },
    );

    testWidgets('without onMove nothing is draggable', (tester) async {
      await pumpGrid(tester, movable: false);
      expect(find.byType(LongPressDraggable<Occurrence>), findsNothing);
      expect(find.byType(DragTarget<Occurrence>), findsNothing);
    });
  });
}
