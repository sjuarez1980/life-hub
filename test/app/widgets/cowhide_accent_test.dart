import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/cowhide_accent.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  testWidgets('paints at the requested size', (tester) async {
    await pumpThemed(tester, const CowhideAccent(width: 90, height: 40));
    expect(tester.getSize(find.byType(CowhideAccent)), const Size(90, 40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('is hidden from screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(tester, const CowhideAccent());
    expect(
      find.descendant(
        of: find.byType(CowhideAccent),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('uses theme colors in dark mode', (tester) async {
    await pumpThemed(tester, const CowhideAccent(), dark: true);
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(CowhideAccent),
        matching: find.byType(CustomPaint),
      ),
    );
    final painter = paint.painter! as CowhidePainter;
    expect(painter.base, PlannerColors.dark.cowhideBase);
    expect(painter.spot, PlannerColors.dark.cowhideSpot);
  });

  test('repaints only when inputs change', () {
    final a = CowhidePainter(
      base: const Color(0xFFFFFFFF),
      spot: const Color(0xFF000000),
      seed: 1,
    );
    final same = CowhidePainter(
      base: const Color(0xFFFFFFFF),
      spot: const Color(0xFF000000),
      seed: 1,
    );
    final other = CowhidePainter(
      base: const Color(0xFFFFFFFF),
      spot: const Color(0xFF000000),
      seed: 2,
    );
    expect(a.shouldRepaint(same), isFalse);
    expect(a.shouldRepaint(other), isTrue);
  });
}
