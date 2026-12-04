import 'package:material_ui/material_ui.dart';

/// The only place raw color values live. Everything else reads colors from
/// the [ThemeData] built in `app_theme.dart`.
///
/// Palette from docs/SPEC.md: blush pink, dusty rose, cream, charcoal.
abstract final class AppColors {
  static const Color blush = Color(0xFFF4B6C2);
  static const Color dustyRose = Color(0xFFC9828F);
  static const Color cream = Color(0xFFFBF3EE);
  static const Color charcoal = Color(0xFF2E2A2B);
  static const Color warmGrey = Color(0xFF6E6466);
  static const Color error = Color(0xFFB3261E);
}
