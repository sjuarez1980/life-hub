import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/widgets/desert_artwork.dart';
import 'package:life_hub/app/widgets/logo_badge.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  testWidgets('logo badge shows its initial and one label for readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(tester, const SizedBox(width: 260, child: LogoBadge()));
    expect(find.text('LH'), findsOneWidget);
    expect(find.bySemanticsLabel('The Life Hub'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the LH monogram fits inside the ring at both sizes', (
    tester,
  ) async {
    for (final (diameter, band) in [(88.0, 120.0), (72.0, 104.0)]) {
      await pumpThemed(
        tester,
        SizedBox(
          width: 260,
          child: LogoBadge(diameter: diameter, bandHeight: band),
        ),
      );
      // On screen, after FittedBox scales it down.
      final text = tester.getRect(find.text('LH'));
      final ring = tester.getRect(
        find.descendant(
          of: find.byType(LogoBadge),
          matching: find.byType(Container),
        ),
      );
      expect(ring.width, diameter);
      expect(text.width, lessThan(diameter * 0.9));
      expect(
        ring.contains(text.topLeft) && ring.contains(text.bottomRight),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('desert artwork paints and is hidden from readers', (
    tester,
  ) async {
    await pumpThemed(
      tester,
      const SizedBox(width: 260, child: DesertArtwork(height: 120)),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(DesertArtwork)).height, 120);
    expect(
      find.descendant(
        of: find.byType(DesertArtwork),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });
}
