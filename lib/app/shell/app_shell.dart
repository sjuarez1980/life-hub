import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/app_shortcuts.dart';
import 'package:life_hub/app/shell/quick_actions.dart';
import 'package:life_hub/app/shell/section_rail.dart';
import 'package:life_hub/app/shell/side_menu.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/reminders/reminder_center.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The frame around every section. Navigation adapts to the window width:
/// - compact (< 600dp): bottom bar + "More" drawer, add button as a FAB
/// - medium (600–839dp): icon rail that can expand to show labels
/// - expanded (840dp+): full side menu that can collapse to an icon rail
class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.sideMenu,
    this.enableKeyboardShortcuts = false,
  });

  final StatefulNavigationShell navigationShell;
  final SideMenuController sideMenu;
  final bool enableKeyboardShortcuts;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  /// Medium-width rail showing labels. Not saved: resets each session.
  bool _railLabels = false;

  AppSection get _current => AppSection.values[widget.navigationShell.currentIndex];

  void _go(AppSection section) {
    widget.navigationShell.goBranch(
      section.index,
      // Tapping the current section again returns to its first page.
      initialLocation: section == _current,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = Breakpoints.of(MediaQuery.sizeOf(context).width);
    return ReminderPermissionPrompt(
      child: AppShortcuts(
        enabled: widget.enableKeyboardShortcuts,
        onSearch: () => QuickActions.openSearch(context),
        onNewItem: () => QuickActions.openAdd(context),
        child: switch (size) {
          WindowSize.compact => _compact(context),
          WindowSize.medium => _withSideNav(
            SectionRail(
              selected: _current,
              onSelected: _go,
              extended: _railLabels,
              onToggle: () => setState(() => _railLabels = !_railLabels),
              toggleTooltip: _railLabels ? 'Hide labels' : 'Show labels',
            ),
          ),
          WindowSize.expanded => ListenableBuilder(
            listenable: widget.sideMenu,
            builder: (context, _) => _withSideNav(
              widget.sideMenu.collapsed
                  ? SectionRail(
                      selected: _current,
                      onSelected: _go,
                      extended: false,
                      onToggle: widget.sideMenu.toggle,
                      toggleTooltip: 'Expand menu',
                    )
                  : SideMenu(
                      selected: _current,
                      onSelected: _go,
                      onCollapse: widget.sideMenu.toggle,
                    ),
            ),
          ),
        },
      ),
    );
  }

  Widget _withSideNav(Widget nav) {
    return Scaffold(
      body: Row(
        children: [
          nav,
          Expanded(child: widget.navigationShell),
        ],
      ),
    );
  }

  /// The section the Calendar tab opens: the default calendar view.
  AppSection get _calendarSection =>
      switch ((ref.watch(plannerSettingsProvider).value ?? const PlannerSettings()).calendarView) {
        DefaultCalendarView.monthly => AppSection.monthly,
        DefaultCalendarView.weekly => AppSection.weekly,
        DefaultCalendarView.daily => AppSection.daily,
      };

  Widget _compact(BuildContext context) {
    final current = _current;
    final calendar = _calendarSection;
    final sections = [for (final s in _bottomBarSections) s == AppSection.monthly ? calendar : s];
    var barIndex = sections.indexOf(current);
    // The month and week pages both belong to the Calendar tab.
    if (barIndex == -1 && (current == AppSection.monthly || current == AppSection.weekly)) {
      barIndex = 1;
    }
    return Scaffold(
      key: _scaffoldKey,
      body: widget.navigationShell,
      floatingActionButton: FloatingActionButton(
        onPressed: () => QuickActions.openAdd(context),
        tooltip: 'Add',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        // Sections without their own tab highlight "More".
        selectedIndex: barIndex == -1 ? sections.length : barIndex,
        onDestinationSelected: (i) {
          if (i == sections.length) {
            _scaffoldKey.currentState!.openDrawer();
          } else {
            _go(sections[i]);
          }
        },
        destinations: [
          for (final (section, label) in _bottomBarTabs)
            NavigationDestination(
              icon: Icon(section.icon),
              selectedIcon: Icon(section.selectedIcon),
              label: label,
            ),
          const NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
      drawer: _MoreDrawer(
        selected: current,
        onSelected: (section) {
          _scaffoldKey.currentState!.closeDrawer();
          _go(section);
        },
      ),
    );
  }

  static const _bottomBarTabs = [
    (AppSection.dashboard, 'Dashboard'),
    (AppSection.monthly, 'Calendar'),
    (AppSection.daily, 'Today'),
    (AppSection.lists, 'Lists'),
  ];

  static final _bottomBarSections = [for (final (s, _) in _bottomBarTabs) s];
}

/// Compact-width drawer listing every section.
class _MoreDrawer extends StatelessWidget {
  const _MoreDrawer({required this.selected, required this.onSelected});

  final AppSection selected;
  final ValueChanged<AppSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    return NavigationDrawer(
      selectedIndex: selected.index,
      onDestinationSelected: (i) => onSelected(AppSection.values[i]),
      children: [
        Padding(
          // Lines the heading up with the destination labels.
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg + AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Text(
            'All sections',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: planner.mutedText),
          ),
        ),
        for (final section in AppSection.values)
          NavigationDrawerDestination(
            icon: Icon(section.icon),
            selectedIcon: Icon(section.selectedIcon),
            label: Text(section.label),
          ),
      ],
    );
  }
}
