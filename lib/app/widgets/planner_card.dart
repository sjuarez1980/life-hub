import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:material_ui/material_ui.dart';

/// Background tone for a [PlannerCard].
enum PlannerCardTone { surface, blush, sand }

/// A header action such as "View All".
@immutable
class PlannerCardAction {
  const PlannerCardAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

/// The standard rounded dashboard card: a script heading with an optional
/// icon and action, then any content.
class PlannerCard extends StatelessWidget {
  const PlannerCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.action,
    this.tone = PlannerCardTone.surface,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  final String title;
  final IconData? icon;
  final PlannerCardAction? action;
  final PlannerCardTone tone;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (tone) {
      PlannerCardTone.surface => (planner.card, scheme.onSurface),
      PlannerCardTone.blush => (planner.blush, planner.onHighlight),
      PlannerCardTone.sand => (planner.sand, planner.onHighlight),
    };
    final action = this.action;

    return Card(
      color: background,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: foreground, size: AppSizes.icon),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(child: ScriptTitle(title, color: foreground)),
                if (action != null)
                  TextButton(
                    onPressed: action.onPressed,
                    style: TextButton.styleFrom(
                      foregroundColor: tone == PlannerCardTone.surface
                          ? scheme.primary
                          : foreground,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(action.label),
                        const SizedBox(width: AppSpacing.xs),
                        const Icon(Icons.arrow_forward, size: AppSizes.iconSm),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            DefaultTextStyle.merge(
              style: TextStyle(color: foreground),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
