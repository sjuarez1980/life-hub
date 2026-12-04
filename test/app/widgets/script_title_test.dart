import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/app_typography.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  TextStyle styleOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style!;

  testWidgets('page level is larger than card level', (tester) async {
    await pumpThemed(
      tester,
      const Column(
        children: [
          ScriptTitle('Page', level: ScriptTitleLevel.page),
          ScriptTitle('Card'),
        ],
      ),
    );
    final page = styleOf(tester, 'Page');
    final card = styleOf(tester, 'Card');
    expect(page.fontFamily, AppFonts.script);
    expect(card.fontFamily, AppFonts.script);
    expect(page.fontSize, greaterThan(card.fontSize!));
  });

  testWidgets('is announced as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(tester, const ScriptTitle("Today's Focus"));
    expect(
      tester.getSemantics(find.text("Today's Focus")),
      matchesSemantics(label: "Today's Focus", isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('color override applies', (tester) async {
    await pumpThemed(
      tester,
      const ScriptTitle('Tinted', color: Color(0xFF123456)),
    );
    expect(styleOf(tester, 'Tinted').color, const Color(0xFF123456));
  });
}
