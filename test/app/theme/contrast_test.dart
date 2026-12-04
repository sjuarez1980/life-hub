import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:life_hub/app/theme/contrast.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('contrast ratio matches known WCAG values', () {
    expect(
      Contrast.ratio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.01),
    );
    expect(
      Contrast.ratio(const Color(0xFF777777), const Color(0xFFFFFFFF)),
      closeTo(4.48, 0.01),
    );
    expect(Contrast.ratio(const Color(0xFF123456), const Color(0xFF123456)), 1);
  });

  for (final (mode, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    group('$mode theme', () {
      final s = theme.colorScheme;
      final p = theme.extension<PlannerColors>()!;

      final textPairs = <String, (Color, Color)>{
        'text on background': (s.onSurface, s.surface),
        'text on card': (s.onSurface, p.card),
        'muted text on background': (p.mutedText, s.surface),
        'muted text on card': (p.mutedText, p.card),
        'button text on primary': (s.onPrimary, s.primary),
        'primary link on card': (s.primary, p.card),
        'primary link on background': (s.primary, s.surface),
        'text on blush': (p.onHighlight, p.blush),
        'text on sand': (p.onHighlight, p.sand),
        'menu text on menu': (p.onMenu, p.menu),
        'error on background': (s.error, s.surface),
      };

      textPairs.forEach((name, pair) {
        test('$name meets AA (4.5:1)', () {
          final ratio = Contrast.ratio(pair.$1, pair.$2);
          expect(
            ratio,
            greaterThanOrEqualTo(Contrast.aaText),
            reason: '$name is ${ratio.toStringAsFixed(2)}:1',
          );
        });
      });

      for (final c in PlannerCategory.values) {
        test('${c.label} color is visible on cards and background (3:1)', () {
          for (final bg in [p.card, s.surface]) {
            final ratio = Contrast.ratio(p.category(c), bg);
            expect(
              ratio,
              greaterThanOrEqualTo(Contrast.aaLargeOrGraphic),
              reason: '${c.label} is ${ratio.toStringAsFixed(2)}:1',
            );
          }
        });
      }
    });
  }
}
