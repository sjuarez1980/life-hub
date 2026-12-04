import 'package:life_hub/app/theme/app_colors.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the app's [ThemeData]. Screens read colors, text styles and shapes
/// from `Theme.of(context)`, never from raw values.
abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.dustyRose,
      primary: AppColors.dustyRose,
      secondary: AppColors.blush,
      surface: AppColors.cream,
      onSurface: AppColors.charcoal,
      onSurfaceVariant: AppColors.warmGrey,
      error: AppColors.error,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    );
  }
}
