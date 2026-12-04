import 'package:life_hub/app/theme/app_colors.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/core/domain/priority.dart';
import 'package:material_ui/material_ui.dart';

/// Planner-specific colors that Material's [ColorScheme] has no slot for.
///
/// Read with `PlannerColors.of(context)`.
@immutable
class PlannerColors extends ThemeExtension<PlannerColors> {
  const PlannerColors({
    required this.card,
    required this.blush,
    required this.sand,
    required this.onHighlight,
    required this.mutedText,
    required this.menu,
    required this.onMenu,
    required this.decorativeRose,
    required this.cowhideBase,
    required this.cowhideSpot,
    required this.categories,
  });

  static const PlannerColors light = PlannerColors(
    card: LightPalette.warmWhite,
    blush: LightPalette.blush,
    sand: LightPalette.sand,
    onHighlight: LightPalette.charcoal,
    mutedText: LightPalette.mutedText,
    menu: LightPalette.charcoal,
    onMenu: LightPalette.onMenu,
    decorativeRose: LightPalette.dustyRoseSoft,
    cowhideBase: LightPalette.cowhideBase,
    cowhideSpot: LightPalette.cowhideSpot,
    categories: LightPalette.categories,
  );

  static const PlannerColors dark = PlannerColors(
    card: DarkPalette.card,
    blush: DarkPalette.blush,
    sand: DarkPalette.sand,
    onHighlight: DarkPalette.text,
    mutedText: DarkPalette.mutedText,
    menu: DarkPalette.menu,
    onMenu: DarkPalette.text,
    decorativeRose: DarkPalette.dustyRoseSoft,
    cowhideBase: DarkPalette.cowhideBase,
    cowhideSpot: DarkPalette.cowhideSpot,
    categories: DarkPalette.categories,
  );

  /// Default card surface (warm white in light mode).
  final Color card;

  /// Pink highlight surface (stat cards, Family Hub).
  final Color blush;

  /// Beige highlight surface.
  final Color sand;

  /// Text and icons on [blush] and [sand].
  final Color onHighlight;

  /// Secondary text (captions, times, hints).
  final Color mutedText;

  /// Navigation menu background.
  final Color menu;

  /// Text and icons on [menu].
  final Color onMenu;

  /// Soft rose for decoration only, never for text.
  final Color decorativeRose;

  final Color cowhideBase;
  final Color cowhideSpot;

  final Map<PlannerCategory, Color> categories;

  Color category(PlannerCategory c) => categories[c]!;

  Color priority(Priority p) => switch (p) {
    Priority.high => category(PlannerCategory.holidays),
    Priority.medium => category(PlannerCategory.school),
    Priority.low => category(PlannerCategory.family),
  };

  static PlannerColors of(BuildContext context) =>
      Theme.of(context).extension<PlannerColors>()!;

  @override
  PlannerColors copyWith({
    Color? card,
    Color? blush,
    Color? sand,
    Color? onHighlight,
    Color? mutedText,
    Color? menu,
    Color? onMenu,
    Color? decorativeRose,
    Color? cowhideBase,
    Color? cowhideSpot,
    Map<PlannerCategory, Color>? categories,
  }) {
    return PlannerColors(
      card: card ?? this.card,
      blush: blush ?? this.blush,
      sand: sand ?? this.sand,
      onHighlight: onHighlight ?? this.onHighlight,
      mutedText: mutedText ?? this.mutedText,
      menu: menu ?? this.menu,
      onMenu: onMenu ?? this.onMenu,
      decorativeRose: decorativeRose ?? this.decorativeRose,
      cowhideBase: cowhideBase ?? this.cowhideBase,
      cowhideSpot: cowhideSpot ?? this.cowhideSpot,
      categories: categories ?? this.categories,
    );
  }

  @override
  PlannerColors lerp(PlannerColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return PlannerColors(
      card: l(card, other.card),
      blush: l(blush, other.blush),
      sand: l(sand, other.sand),
      onHighlight: l(onHighlight, other.onHighlight),
      mutedText: l(mutedText, other.mutedText),
      menu: l(menu, other.menu),
      onMenu: l(onMenu, other.onMenu),
      decorativeRose: l(decorativeRose, other.decorativeRose),
      cowhideBase: l(cowhideBase, other.cowhideBase),
      cowhideSpot: l(cowhideSpot, other.cowhideSpot),
      categories: {
        for (final c in PlannerCategory.values)
          c: l(category(c), other.category(c)),
      },
    );
  }
}
