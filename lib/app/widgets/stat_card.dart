import 'dart:ui' show ImageFilter;

import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/app_typography.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:material_ui/material_ui.dart';

enum StatCardTone { blush, sand }

/// A summary tile: icon, big number and label, e.g. "12 Tasks Today".
/// Tapping opens the related filtered view.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.onTap,
    this.tone = StatCardTone.blush,
    this.private = false,
  });

  /// Already-formatted value, e.g. "12". Pass real counts only.
  final String value;
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final StatCardTone tone;

  /// Privacy mode: the number is blurred, and screen readers hear
  /// "Hidden" instead of it.
  final bool private;

  /// How much a private number is blurred.
  static const privateBlur = 7.0;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final background = switch (tone) {
      StatCardTone.blush => planner.blush,
      StatCardTone.sand => planner.sand,
    };
    final foreground = planner.onHighlight;
    final radius = BorderRadius.circular(AppRadii.card);

    // One merged node: "12 Tasks Today", a button with a tap action.
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Material(
          color: background,
          elevation: AppElevation.card,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Semantics(
              label: private ? 'Hidden $label' : '$value $label',
              excludeSemantics: true,
              child: _content(foreground, textTheme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _blurIfPrivate(Widget value) => private
      ? ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: privateBlur, sigmaY: privateBlur),
          child: value,
        )
      : value;

  Widget _content(Color foreground, TextTheme textTheme) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: foreground, size: AppSizes.iconLg),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: _blurIfPrivate(
                    Text(
                      value,
                      style: AppTypography.statNumber().copyWith(
                        color: foreground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: textTheme.titleSmall?.copyWith(color: foreground),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
