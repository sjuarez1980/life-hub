import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows The Life Hub title and tagline', (tester) async {
    await tester.pumpWidget(const LifeHubApp());

    expect(find.text('The Life Hub'), findsOneWidget);
    expect(find.text('Plan it. Do it. Love this life.'), findsOneWidget);
  });

  for (final width in [400.0, 700.0, 1000.0, 1920.0]) {
    testWidgets('renders without overflow at ${width.toInt()}px wide', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const LifeHubApp());

      expect(tester.takeException(), isNull);
      expect(find.text('The Life Hub'), findsOneWidget);
    });
  }
}
