import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/widgets/stat_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  testWidgets('shows value, label and icon, and is tappable', (tester) async {
    var taps = 0;
    await pumpThemed(
      tester,
      SizedBox(
        width: 180,
        child: StatCard(
          value: '12',
          label: 'Tasks Today',
          icon: Icons.check_circle_outline,
          onTap: () => taps++,
        ),
      ),
    );
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Tasks Today'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    await tester.tap(find.byType(StatCard));
    expect(taps, 1);
  });

  testWidgets('reads as one button to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(
      tester,
      SizedBox(
        width: 180,
        child: StatCard(
          value: '3',
          label: 'Upcoming Events',
          icon: Icons.event,
          onTap: () {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(StatCard)),
      matchesSemantics(
        label: '3 Upcoming Events',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('meets the 48dp touch target', (tester) async {
    await pumpThemed(
      tester,
      SizedBox(
        width: 180,
        child: StatCard(
          value: '1',
          label: 'Workout',
          icon: Icons.fitness_center,
          onTap: () {},
        ),
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('handles large text without overflow', (tester) async {
    await pumpThemed(
      tester,
      const SizedBox(
        width: 160,
        child: StatCard(
          value: '12',
          label: 'Family Activities',
          icon: Icons.favorite_border,
        ),
      ),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('private: the number is blurred and not read out', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpThemed(
      tester,
      const SizedBox(
        width: 180,
        child: StatCard(value: '12', label: 'Tasks Today', icon: Icons.check, private: true),
      ),
    );
    expect(find.byType(ImageFiltered), findsOneWidget);
    expect(find.bySemanticsLabel('Hidden Tasks Today'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('12')), findsNothing);
    semantics.dispose();
  });
}
