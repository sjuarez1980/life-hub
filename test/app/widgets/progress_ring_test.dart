import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/widgets/progress_ring.dart';

import '../../helpers/pump_themed.dart';

void main() {
  testWidgets('shows percentage, caption and detail', (tester) async {
    await pumpThemed(
      tester,
      const ProgressRing(value: 0.72, caption: 'Workouts', detail: '(3/4)'),
    );
    expect(find.text('72%'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);
    expect(find.text('(3/4)'), findsOneWidget);
  });

  testWidgets('custom center label replaces the percentage', (tester) async {
    await pumpThemed(
      tester,
      const ProgressRing(value: 0.9, centerLabel: '7.5h', caption: 'Sleep'),
    );
    expect(find.text('7.5h'), findsOneWidget);
    expect(find.text('90%'), findsNothing);
  });

  testWidgets('no data shows a dash, never a made-up number', (tester) async {
    await pumpThemed(tester, const ProgressRing(value: null, caption: 'Water'));
    expect(find.text('—'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('values outside 0..1 are clamped', (tester) async {
    await pumpThemed(tester, const ProgressRing(value: 1.5, caption: 'Over'));
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('screen readers hear caption and value', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(tester, const ProgressRing(value: null, caption: 'Water'));
    expect(
      tester.getSemantics(find.byType(ProgressRing)),
      matchesSemantics(label: 'Water', value: 'No data yet'),
    );
    handle.dispose();
  });
}
