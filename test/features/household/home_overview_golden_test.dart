@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/features/household/home_overview_view.dart';
import 'package:life_hub/features/household/household_page.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/home_overview_seed.dart';
import '../../helpers/pump_app.dart';

/// Pixel snapshots of the Home & Household overview at each window size,
/// with nothing saved and with a typical household. Made on Windows;
/// regenerate with:
///   flutter test --update-goldens --tags golden
void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  for (final (size, width, height) in [
    ('compact', TestWidths.compact, 2600.0),
    ('medium', TestWidths.medium, 1800.0),
    ('expanded', TestWidths.expanded, 1100.0),
  ]) {
    for (final filled in [false, true]) {
      final data = filled ? 'fixture' : 'empty';
      testWidgets('$size, $data', (tester) async {
        final db = memoryDatabase();
        addTearDown(db.close);
        await pumpApp(
          tester,
          width: width,
          height: height,
          database: db,
          location: '/household',
          overrides: [clockProvider.overrideWithValue(() => overviewNow)],
        );
        await settle(tester);
        if (filled) {
          final c = ProviderScope.containerOf(tester.element(find.byType(HomeOverview)));
          for (final step in overviewSeed(OverviewSeedIds())) {
            await tester.runAsync(() => step(c));
            await settle(tester);
          }
        }
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(HouseholdPage),
          matchesGoldenFile('goldens/home_overview_${size}_$data.png'),
        );
      });
    }
  }
}
