import 'package:life_hub/app/theme/app_colors.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/app_typography.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the app's light and dark [ThemeData]. Screens read colors, text
/// styles and shapes from `Theme.of(context)`, never from raw values.
abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: LightPalette.dustyRose)
        .copyWith(
          primary: LightPalette.dustyRose,
          onPrimary: LightPalette.onPrimary,
          primaryContainer: LightPalette.blush,
          onPrimaryContainer: LightPalette.charcoal,
          secondary: LightPalette.dustyRose,
          onSecondary: LightPalette.onPrimary,
          secondaryContainer: LightPalette.sand,
          onSecondaryContainer: LightPalette.charcoal,
          surface: LightPalette.cream,
          onSurface: LightPalette.charcoal,
          onSurfaceVariant: LightPalette.mutedText,
          surfaceContainerLowest: LightPalette.warmWhite,
          surfaceContainerLow: LightPalette.warmWhite,
          surfaceContainer: LightPalette.warmWhite,
          outline: LightPalette.mutedText,
          outlineVariant: LightPalette.outline,
          error: LightPalette.error,
        );
    return _build(scheme, PlannerColors.light);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: DarkPalette.dustyRose,
          brightness: Brightness.dark,
        ).copyWith(
          primary: DarkPalette.dustyRose,
          onPrimary: DarkPalette.onPrimary,
          primaryContainer: DarkPalette.blush,
          onPrimaryContainer: DarkPalette.text,
          secondary: DarkPalette.dustyRose,
          onSecondary: DarkPalette.onPrimary,
          secondaryContainer: DarkPalette.sand,
          onSecondaryContainer: DarkPalette.text,
          surface: DarkPalette.charcoal,
          onSurface: DarkPalette.text,
          onSurfaceVariant: DarkPalette.mutedText,
          surfaceContainerLowest: DarkPalette.card,
          surfaceContainerLow: DarkPalette.card,
          surfaceContainer: DarkPalette.card,
          outline: DarkPalette.mutedText,
          outlineVariant: DarkPalette.outline,
          error: DarkPalette.error,
        );
    return _build(scheme, PlannerColors.dark);
  }

  static ThemeData _build(ColorScheme scheme, PlannerColors planner) {
    final textTheme = AppTypography.textTheme().apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.card),
    );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: AppFonts.body,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [planner, ScriptTextStyles.withColor(scheme.onSurface)],
      cardTheme: CardThemeData(
        color: planner.card,
        elevation: AppElevation.card,
        margin: EdgeInsets.zero,
        shape: cardShape,
        clipBehavior: Clip.antiAlias,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: AppSpacing.md,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const CircleBorder(),
        side: BorderSide(color: scheme.outline, width: 1.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      // Bottom bar (compact): card surface with a blush indicator.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: planner.card,
        indicatorColor: planner.blush,
        elevation: AppElevation.raised,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? planner.onHighlight
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium!.copyWith(color: scheme.onSurface),
        ),
      ),
      // Icon rail (medium, and the collapsed wide menu): dark like the menu.
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: planner.menu,
        indicatorColor: planner.blush,
        selectedIconTheme: IconThemeData(color: planner.onHighlight),
        unselectedIconTheme: IconThemeData(color: planner.onMenu),
        selectedLabelTextStyle: textTheme.labelLarge!.copyWith(
          color: planner.onMenu,
        ),
        unselectedLabelTextStyle: textTheme.labelLarge!.copyWith(
          color: planner.onMenu,
        ),
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: planner.card,
        indicatorColor: planner.blush,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelLarge!.copyWith(color: scheme.onSurface),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      // Material's dialog width: without a cap, a dialog with a long
      // sentence stretches across a wide browser window.
      dialogTheme: const DialogThemeData(
        constraints: BoxConstraints(
          minWidth: AppSizes.dialogMinWidth,
          maxWidth: AppSizes.dialogMaxWidth,
        ),
      ),
    );
  }
}
