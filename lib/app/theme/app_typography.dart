import 'package:material_ui/material_ui.dart';

/// Font families bundled in `assets/fonts` (declared in pubspec.yaml).
abstract final class AppFonts {
  /// Body and UI text. A variable font: weight is set through the `wght`
  /// axis, so always change weight with [TextStyleWeight.withWeight].
  static const String body = 'Nunito';

  /// Script display font. Only for page titles and card headings, 22sp+.
  static const String script = 'GreatVibes';

  /// Smallest size the script font may be used at.
  static const double scriptMinSize = 22;
}

extension TextStyleWeight on TextStyle {
  /// Sets [fontWeight] and the matching variable-font `wght` axis, so the
  /// weight renders correctly with the variable Nunito font.
  TextStyle withWeight(FontWeight weight) => copyWith(
    fontWeight: weight,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
  );
}

abstract final class AppTypography {
  static TextStyle _nunito(
    double size,
    FontWeight weight, {
    double height = 1.35,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: AppFonts.body,
      fontSize: size,
      height: height,
      letterSpacing: letterSpacing,
    ).withWeight(weight);
  }

  /// Material text theme, all in Nunito. Sizes follow Material 3.
  /// Colors are applied by the theme, so none are set here.
  static TextTheme textTheme() {
    return TextTheme(
      displayLarge: _nunito(57, FontWeight.w400, height: 1.12),
      displayMedium: _nunito(45, FontWeight.w400, height: 1.15),
      displaySmall: _nunito(36, FontWeight.w400, height: 1.2),
      headlineLarge: _nunito(32, FontWeight.w600, height: 1.25),
      headlineMedium: _nunito(28, FontWeight.w600, height: 1.28),
      headlineSmall: _nunito(24, FontWeight.w600, height: 1.3),
      titleLarge: _nunito(22, FontWeight.w700, height: 1.3),
      titleMedium: _nunito(16, FontWeight.w700, letterSpacing: 0.1),
      titleSmall: _nunito(14, FontWeight.w700, letterSpacing: 0.1),
      bodyLarge: _nunito(16, FontWeight.w400, height: 1.5),
      bodyMedium: _nunito(14, FontWeight.w400, height: 1.45),
      bodySmall: _nunito(12, FontWeight.w400, height: 1.35),
      labelLarge: _nunito(14, FontWeight.w600, letterSpacing: 0.1),
      labelMedium: _nunito(12, FontWeight.w600, letterSpacing: 0.3),
      labelSmall: _nunito(11, FontWeight.w600, letterSpacing: 0.4),
    );
  }

  /// Big numbers on stat cards.
  static TextStyle statNumber() => _nunito(32, FontWeight.w800, height: 1.1);
}

/// Script-font styles, read with `ScriptTextStyles.of(context)`.
@immutable
class ScriptTextStyles extends ThemeExtension<ScriptTextStyles> {
  const ScriptTextStyles({required this.pageTitle, required this.cardTitle});

  factory ScriptTextStyles.withColor(Color color) => ScriptTextStyles(
    pageTitle: TextStyle(
      fontFamily: AppFonts.script,
      fontSize: 44,
      height: 1.2,
      color: color,
    ),
    cardTitle: TextStyle(
      fontFamily: AppFonts.script,
      fontSize: 28,
      height: 1.2,
      color: color,
    ),
  );

  /// Page titles ("Good Morning", "December 2025").
  final TextStyle pageTitle;

  /// Card headings ("Today's Focus", "Grocery List").
  final TextStyle cardTitle;

  static ScriptTextStyles of(BuildContext context) =>
      Theme.of(context).extension<ScriptTextStyles>()!;

  @override
  ScriptTextStyles copyWith({TextStyle? pageTitle, TextStyle? cardTitle}) =>
      ScriptTextStyles(
        pageTitle: pageTitle ?? this.pageTitle,
        cardTitle: cardTitle ?? this.cardTitle,
      );

  @override
  ScriptTextStyles lerp(ScriptTextStyles? other, double t) {
    if (other == null) return this;
    return ScriptTextStyles(
      pageTitle: TextStyle.lerp(pageTitle, other.pageTitle, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
    );
  }
}
