import 'package:life_hub/core/domain/planner_category.dart';
import 'package:material_ui/material_ui.dart';

/// The only place raw color values live. Widgets read colors from
/// `Theme.of(context).colorScheme` or the `PlannerColors` theme extension.
///
/// Every text/background pair here is checked for WCAG AA contrast in
/// `test/app/theme/contrast_test.dart`.
abstract final class LightPalette {
  /// Page background.
  static const Color cream = Color(0xFFF7EDE7);

  /// Card surface.
  static const Color warmWhite = Color(0xFFFFFAF7);

  /// Pink highlight cards.
  static const Color blush = Color(0xFFF6C9D2);

  /// Beige highlight cards.
  static const Color sand = Color(0xFFEFDDD0);

  /// Primary: buttons, links, active states. Dark enough for text.
  static const Color dustyRose = Color(0xFF9E4F63);

  /// Soft rose for decoration only, never for text.
  static const Color dustyRoseSoft = Color(0xFFC98A97);

  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Main text and the navigation menu.
  static const Color charcoal = Color(0xFF2B2627);
  static const Color mutedText = Color(0xFF6A5D60);
  static const Color outline = Color(0xFFE3D3CC);
  static const Color onMenu = Color(0xFFF7EDE7);
  static const Color error = Color(0xFFB3261E);
  static const Color cowhideBase = Color(0xFFF3E6DC);
  static const Color cowhideSpot = Color(0xFF3A2F2C);

  static const Map<PlannerCategory, Color> categories = {
    PlannerCategory.work: Color(0xFFC2577A),
    PlannerCategory.family: Color(0xFF4F77B0),
    PlannerCategory.appointments: Color(0xFF2F8A84),
    PlannerCategory.sports: Color(0xFF4E8C3F),
    PlannerCategory.personal: Color(0xFF8B5FAA),
    PlannerCategory.school: Color(0xFFB5781E),
    PlannerCategory.holidays: Color(0xFFB8473F),
    PlannerCategory.health: Color(0xFFCC6A48),
    PlannerCategory.finance: Color(0xFF86693A),
    PlannerCategory.home: Color(0xFF5B7486),
  };
}

/// Sunset desert scene at the bottom of the side menu. Decoration only.
abstract final class DesertPalette {
  static const Color skyTop = Color(0xFF3B2A35);
  static const Color skyGlow = Color(0xFFD98C8C);
  static const Color sun = Color(0xFFF4C9A8);
  static const Color farMountain = Color(0xFF8C5A6B);
  static const Color nearMountain = Color(0xFF5A3A47);
  static const Color silhouette = Color(0xFF1E1719);
}

abstract final class DarkPalette {
  /// Page background.
  static const Color charcoal = Color(0xFF1C1819);

  /// Card surface.
  static const Color card = Color(0xFF2A2426);
  static const Color blush = Color(0xFF5A3A43);
  static const Color sand = Color(0xFF473B35);

  /// Primary accent.
  static const Color dustyRose = Color(0xFFE8A3B3);
  static const Color dustyRoseSoft = Color(0xFFB07482);
  static const Color onPrimary = Color(0xFF2B1A1F);
  static const Color text = Color(0xFFF5ECE8);
  static const Color mutedText = Color(0xFFC7B9BC);
  static const Color outline = Color(0xFF4A4043);
  static const Color menu = Color(0xFF141112);
  static const Color error = Color(0xFFF2B8B5);
  static const Color cowhideBase = Color(0xFF3A3133);
  static const Color cowhideSpot = Color(0xFF120E0F);

  static const Map<PlannerCategory, Color> categories = {
    PlannerCategory.work: Color(0xFFEE8FAD),
    PlannerCategory.family: Color(0xFF8FB2E8),
    PlannerCategory.appointments: Color(0xFF6CC7BF),
    PlannerCategory.sports: Color(0xFF8CC97A),
    PlannerCategory.personal: Color(0xFFC39BE0),
    PlannerCategory.school: Color(0xFFE6B05C),
    PlannerCategory.holidays: Color(0xFFEE8A80),
    PlannerCategory.health: Color(0xFFF2A184),
    PlannerCategory.finance: Color(0xFFCDB083),
    PlannerCategory.home: Color(0xFF9DB7C9),
  };
}
