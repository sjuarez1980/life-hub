import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/app_typography.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/desert_artwork.dart';
import 'package:life_hub/app/widgets/logo_badge.dart';
import 'package:material_ui/material_ui.dart';

/// The full decorative side menu for wide screens: logo badge, tagline,
/// every section, "You got this" and the desert artwork.
class SideMenu extends StatelessWidget {
  const SideMenu({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onCollapse,
  });

  static const double width = 260;

  final AppSection selected;
  final ValueChanged<AppSection> onSelected;
  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    final script = ScriptTextStyles.of(context).cardTitle
        .copyWith(color: planner.onMenu);

    return Material(
      color: planner.menu,
      child: SizedBox(
        width: width,
        // A plain column (not a lazy list) so every item is always built;
        // the bottom artwork sits at the bottom when there is spare room.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      children: [
                        const LogoBadge(),
                        Positioned(
                          top: AppSpacing.xs,
                          right: AppSpacing.xs,
                          child: IconButton.filled(
                            onPressed: onCollapse,
                            tooltip: 'Collapse menu',
                            style: IconButton.styleFrom(
                              backgroundColor: planner.menu,
                              foregroundColor: planner.onMenu,
                            ),
                            icon: const Icon(Icons.menu_open),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      child: Text(
                        'Plan it.\nDo it.\nLove this life.',
                        style: script,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: Column(
                        children: [
                          for (final section in AppSection.values)
                            _SideMenuItem(
                              section: section,
                              selected: section == selected,
                              onTap: () => onSelected(section),
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'You got this ♡',
                      style: script,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const DesertArtwork(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SideMenuItem extends StatelessWidget {
  const _SideMenuItem({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final AppSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    final foreground = selected ? planner.onHighlight : planner.onMenu;
    final radius = BorderRadius.circular(AppRadii.md);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          type: selected ? MaterialType.canvas : MaterialType.transparency,
          color: selected ? planner.blush : null,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget - AppSpacing.xs,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Icon(
                      selected ? section.selectedIcon : section.icon,
                      color: foreground,
                      size: AppSizes.icon,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        section.label,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: foreground),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
