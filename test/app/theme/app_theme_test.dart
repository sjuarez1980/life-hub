import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:life_hub/app/theme/app_typography.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  test('both themes provide the planner extensions', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      expect(theme.extension<PlannerColors>(), isNotNull);
      expect(theme.extension<ScriptTextStyles>(), isNotNull);
    }
    expect(AppTheme.light().brightness, Brightness.light);
    expect(AppTheme.dark().brightness, Brightness.dark);
  });

  test('all Material text styles use Nunito with a matching wght axis', () {
    final styles = AppTheme.light().textTheme;
    for (final style in [
      styles.displayLarge,
      styles.headlineSmall,
      styles.titleLarge,
      styles.titleMedium,
      styles.bodyLarge,
      styles.bodyMedium,
      styles.labelLarge,
      styles.labelSmall,
    ]) {
      expect(style!.fontFamily, AppFonts.body);
      final wght = style.fontVariations!.single;
      expect(wght.axis, 'wght');
      expect(wght.value, style.fontWeight!.value.toDouble());
    }
  });

  test('script styles use the script font at 22sp or larger', () {
    final script = AppTheme.light().extension<ScriptTextStyles>()!;
    for (final style in [script.pageTitle, script.cardTitle]) {
      expect(style.fontFamily, AppFonts.script);
      expect(style.fontSize, greaterThanOrEqualTo(AppFonts.scriptMinSize));
    }
  });

  test('withWeight sets weight and the variable-font axis together', () {
    final style = const TextStyle().withWeight(FontWeight.w700);
    expect(style.fontWeight, FontWeight.w700);
    expect(style.fontVariations!.single.value, 700);
  });

  testWidgets('script text follows the system font-size setting', (
    tester,
  ) async {
    await pumpThemed(tester, const ScriptTitle('Today'), textScale: 2);
    final paragraph = tester.renderObject<RenderParagraph>(find.text('Today'));
    expect(paragraph.textScaler.scale(10), 20);
  });
}
