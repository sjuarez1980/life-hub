import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A NavigationRail listing every section, with a toggle button at the top.
/// Scrolls when the window is too short for all fifteen sections.
class SectionRail extends StatelessWidget {
  const SectionRail({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.extended,
    required this.onToggle,
    required this.toggleTooltip,
  });

  final AppSection selected;
  final ValueChanged<AppSection> onSelected;

  /// Shows labels next to the icons.
  final bool extended;
  final VoidCallback onToggle;
  final String toggleTooltip;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => ColoredBox(
        color: planner.menu,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: NavigationRail(
                extended: extended,
                selectedIndex: selected.index,
                onDestinationSelected: (i) => onSelected(AppSection.values[i]),
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: IconButton(
                    onPressed: onToggle,
                    tooltip: toggleTooltip,
                    color: planner.onMenu,
                    icon: Icon(extended ? Icons.menu_open : Icons.menu),
                  ),
                ),
                destinations: [
                  for (final section in AppSection.values)
                    NavigationRailDestination(
                      icon: Tooltip(
                        message: section.label,
                        child: Icon(section.icon),
                      ),
                      selectedIcon: Tooltip(
                        message: section.label,
                        child: Icon(section.selectedIcon),
                      ),
                      label: Text(section.label),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
