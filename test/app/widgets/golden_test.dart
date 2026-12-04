@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/app/widgets/stat_card.dart';
import 'package:material_ui/material_ui.dart';

/// Pixel snapshots of key widgets. Font rendering differs slightly between
/// operating systems; these images were made on Windows. Regenerate with:
///   flutter test --update-goldens --tags golden
void main() {
  Future<void> pumpGolden(
    WidgetTester tester,
    Widget child, {
    required bool dark,
    Size size = const Size(360, 260),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: RepaintBoundary(key: const Key('golden'), child: child),
            ),
          ),
        ),
      ),
    );
  }

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('PlannerCard $mode', (tester) async {
      await pumpGolden(
        tester,
        PlannerCard(
          title: 'Health Goals',
          icon: Icons.fitness_center,
          action: PlannerCardAction(label: 'View All', onPressed: () {}),
          child: const Text('Card content goes here.'),
        ),
        dark: dark,
      );
      await expectLater(
        find.byKey(const Key('golden')),
        matchesGoldenFile('goldens/planner_card_$mode.png'),
      );
    });

    testWidgets('StatCard $mode', (tester) async {
      await pumpGolden(
        tester,
        SizedBox(
          width: 180,
          child: StatCard(
            value: '12',
            label: 'Tasks Today',
            icon: Icons.check_circle_outline,
            onTap: () {},
          ),
        ),
        dark: dark,
      );
      await expectLater(
        find.byKey(const Key('golden')),
        matchesGoldenFile('goldens/stat_card_$mode.png'),
      );
    });

    testWidgets('EmptyState $mode', (tester) async {
      await pumpGolden(
        tester,
        EmptyState(
          icon: Icons.shopping_basket_outlined,
          message: 'Your grocery list is empty.',
          actionLabel: 'Add item',
          onAction: () {},
        ),
        dark: dark,
        size: const Size(360, 300),
      );
      await expectLater(
        find.byKey(const Key('golden')),
        matchesGoldenFile('goldens/empty_state_$mode.png'),
      );
    });
  }
}
