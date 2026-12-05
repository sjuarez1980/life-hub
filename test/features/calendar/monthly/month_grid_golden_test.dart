@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/monthly/month_grid.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/month_fixtures.dart';

/// Pixel snapshots of the month grid at each window size. Made on Windows;
/// regenerate with:
///   flutter test --update-goldens --tags golden
void main() {
  Future<void> pumpGolden(
    WidgetTester tester, {
    required double width,
    required double rowHeight,
    bool dotsOnly = false,
    bool dark = false,
    int weekStart = DateTime.sunday,
  }) async {
    final height = rowHeight * 5 + 64;
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: RepaintBoundary(
              key: const Key('golden'),
              child: MonthGrid(
                month: MonthFixtures.month,
                weekStart: weekStart,
                today: MonthFixtures.today,
                selected: LocalDate(2026, 12, 9),
                occurrences: MonthFixtures.occurrences(),
                categoryOf: MonthFixtures.categoryOf,
                rowHeight: rowHeight,
                dotsOnly: dotsOnly,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> snap(String name) => expectLater(
    find.byKey(const Key('golden')),
    matchesGoldenFile('goldens/month_grid_$name.png'),
  );

  testWidgets('compact: dots only', (tester) async {
    await pumpGolden(
      tester,
      width: 400,
      rowHeight: AppSizes.calendarRowCompact,
      dotsOnly: true,
    );
    await snap('compact');
  });

  testWidgets('medium: labels and overflow', (tester) async {
    await pumpGolden(tester, width: 700, rowHeight: AppSizes.calendarRowMin);
    await snap('medium');
  });

  testWidgets('expanded: up to three labels', (tester) async {
    await pumpGolden(tester, width: 1100, rowHeight: 120);
    await snap('expanded');
  });

  testWidgets('expanded, dark, week from Monday', (tester) async {
    await pumpGolden(
      tester,
      width: 1100,
      rowHeight: 120,
      dark: true,
      weekStart: DateTime.monday,
    );
    await snap('expanded_dark_monday');
  });
}
