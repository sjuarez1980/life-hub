import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/core/domain/priority.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

Color _dotColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox).last);
  return (box.decoration as BoxDecoration).color!;
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('every category uses its theme color (dark: $dark)', (
      tester,
    ) async {
      final colors = dark ? PlannerColors.dark : PlannerColors.light;
      for (final c in PlannerCategory.values) {
        await pumpThemed(tester, CategoryDot(c), dark: dark);
        expect(_dotColor(tester), colors.category(c));
      }
    });
  }

  testWidgets('category dot has the category name as its label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(tester, const CategoryDot(PlannerCategory.sports));
    expect(find.bySemanticsLabel('Sports'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('custom size applies', (tester) async {
    await pumpThemed(tester, const CategoryDot(PlannerCategory.work, size: 14));
    expect(tester.getSize(find.byType(CategoryDot)), const Size(14, 14));
  });

  testWidgets('priority dot announces its level', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(tester, const PriorityDot(Priority.medium));
    expect(find.bySemanticsLabel('Medium priority'), findsOneWidget);
    handle.dispose();
  });
}
