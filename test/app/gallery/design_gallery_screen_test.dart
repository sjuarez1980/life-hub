import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/app.dart';
import 'package:life_hub/app/gallery/design_gallery_screen.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:life_hub/app/widgets/stat_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final width in [400.0, 700.0, 1000.0, 1920.0]) {
    testWidgets('renders light and dark panels at ${width.toInt()}px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const DesignGalleryScreen()),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Light mode'), findsOneWidget);
      expect(find.text('Dark mode', skipOffstage: false), findsOneWidget);
      expect(find.byType(StatCard, skipOffstage: false), findsNWidgets(4));
    });
  }

  testWidgets('placeholder screen opens the gallery in debug builds', (
    tester,
  ) async {
    await tester.pumpWidget(const LifeHubApp());
    await tester.tap(find.text('Design gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(DesignGalleryScreen), findsOneWidget);
  });
}
