import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  testWidgets('shows script title, icon and content', (tester) async {
    await pumpThemed(
      tester,
      const PlannerCard(
        title: 'Grocery List',
        icon: Icons.shopping_cart_outlined,
        child: Text('content'),
      ),
    );
    expect(find.widgetWithText(ScriptTitle, 'Grocery List'), findsOneWidget);
    expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);
    expect(find.text('content'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('action button calls back', (tester) async {
    var taps = 0;
    await pumpThemed(
      tester,
      PlannerCard(
        title: 'Health Goals',
        action: PlannerCardAction(label: 'View All', onPressed: () => taps++),
        child: const SizedBox(),
      ),
    );
    await tester.tap(find.text('View All'));
    expect(taps, 1);
  });

  testWidgets('blush tone uses the blush surface', (tester) async {
    await pumpThemed(
      tester,
      const PlannerCard(
        title: 'Family Hub',
        tone: PlannerCardTone.blush,
        child: SizedBox(),
      ),
    );
    final card = tester.widget<Card>(find.byType(Card));
    expect(card.color, PlannerColors.light.blush);
  });

  testWidgets('long titles do not overflow on a narrow card', (tester) async {
    await pumpThemed(
      tester,
      SizedBox(
        width: 220,
        child: PlannerCard(
          title: 'A very long card heading that keeps going',
          icon: Icons.star_outline,
          action: PlannerCardAction(label: 'View All', onPressed: () {}),
          child: const SizedBox(),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
