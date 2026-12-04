import 'package:material_ui/material_ui.dart';

/// Every top-level section of the app, in menu order. The enum index is
/// also the section's branch index in the router.
enum AppSection {
  dashboard(
    path: '/',
    label: 'Dashboard',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    emptyMessage:
        'Your day at a glance will show up here once you add tasks, '
        'events and plans.',
    emptyAction: 'Add something',
  ),
  monthly(
    path: '/monthly',
    label: 'Monthly',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month,
    emptyMessage: 'No events this month yet.',
    emptyAction: 'Add event',
  ),
  weekly(
    path: '/weekly',
    label: 'Weekly',
    icon: Icons.view_week_outlined,
    selectedIcon: Icons.view_week,
    emptyMessage: 'Nothing planned for this week yet.',
    emptyAction: 'Add task',
  ),
  daily(
    path: '/daily',
    label: 'Daily',
    icon: Icons.today_outlined,
    selectedIcon: Icons.today,
    emptyMessage: "Nothing on today's agenda yet.",
    emptyAction: 'Add task',
  ),
  family(
    path: '/family',
    label: 'Family',
    icon: Icons.people_outline,
    selectedIcon: Icons.people,
    emptyMessage: "Add family members to keep everyone's plans together.",
    emptyAction: 'Add family member',
  ),
  household(
    path: '/household',
    label: 'Home & Household',
    icon: Icons.house_outlined,
    selectedIcon: Icons.house,
    emptyMessage: 'No home projects or routines yet.',
    emptyAction: 'Add project',
  ),
  finances(
    path: '/finances',
    label: 'Finances',
    icon: Icons.payments_outlined,
    selectedIcon: Icons.payments,
    emptyMessage: 'No budgets or bills yet.',
    emptyAction: 'Add bill',
  ),
  health(
    path: '/health',
    label: 'Health & Wellness',
    icon: Icons.favorite_border,
    selectedIcon: Icons.favorite,
    emptyMessage: 'No appointments or wellness goals yet.',
    emptyAction: 'Add appointment',
  ),
  work(
    path: '/work',
    label: 'Work',
    icon: Icons.work_outline,
    selectedIcon: Icons.work,
    emptyMessage: 'No work projects or tasks yet.',
    emptyAction: 'Add project',
  ),
  personal(
    path: '/personal',
    label: 'Personal',
    icon: Icons.person_outline,
    selectedIcon: Icons.person,
    emptyMessage: 'No personal goals yet.',
    emptyAction: 'Add goal',
  ),
  notes(
    path: '/notes',
    label: 'Notes',
    icon: Icons.sticky_note_2_outlined,
    selectedIcon: Icons.sticky_note_2,
    emptyMessage: 'No notes yet.',
    emptyAction: 'Add note',
  ),
  lists(
    path: '/lists',
    label: 'Lists',
    icon: Icons.checklist,
    selectedIcon: Icons.checklist,
    emptyMessage: 'No lists yet.',
    emptyAction: 'New list',
  ),
  recipes(
    path: '/recipes',
    label: 'Recipes',
    icon: Icons.restaurant_menu,
    selectedIcon: Icons.restaurant_menu,
    emptyMessage: 'No recipes saved yet.',
    emptyAction: 'Add recipe',
  ),
  memories(
    path: '/memories',
    label: 'Memories',
    icon: Icons.photo_camera_outlined,
    selectedIcon: Icons.photo_camera,
    emptyMessage: 'No memories saved yet.',
    emptyAction: 'Add memory',
  ),
  settings(
    path: '/settings',
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    emptyMessage:
        'Profile, appearance and notification settings are coming soon.',
  );

  const AppSection({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.emptyMessage,
    this.emptyAction,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Shown while the section has nothing saved.
  final String emptyMessage;

  /// Label of the empty-state button, or null for none.
  final String? emptyAction;
}
