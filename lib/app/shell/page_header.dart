import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/quick_actions.dart';
import 'package:life_hub/app/shell/sync_status_indicator.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/core/utils/dates.dart';
import 'package:life_hub/features/reminders/reminder_center.dart';
import 'package:material_ui/material_ui.dart';

/// Top of every section page: the script page title (or the greeting on
/// the Dashboard), the sync status, the reminder bell and, on medium and
/// wider windows, the global add button.
/// On compact windows the add button is the shell's FAB instead.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.section, this.now});

  final AppSection section;

  /// Current time, for the Dashboard greeting. Defaults to now.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final compact =
        Breakpoints.of(MediaQuery.sizeOf(context).width) == WindowSize.compact;
    final title = section == AppSection.dashboard
        ? _DashboardGreeting(now: now ?? DateTime.now())
        : ScriptTitle(section.label, level: ScriptTitleLevel.page);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? AppSpacing.md : AppSpacing.lg,
        AppSpacing.md,
        compact ? AppSpacing.md : AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(child: title),
          const SizedBox(width: AppSpacing.sm),
          SyncStatusIndicator(compact: compact),
          const ReminderBell(),
          if (!compact) ...[
            const SizedBox(width: AppSpacing.md),
            FilledButton.icon(
              onPressed: () => QuickActions.openAdd(context),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Greeting area on the Dashboard. The name, weather and quote arrive in
/// later steps; for now it shows the time-of-day greeting and the date.
class _DashboardGreeting extends StatelessWidget {
  const _DashboardGreeting({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScriptTitle(Dates.greeting(now), level: ScriptTitleLevel.page),
        Text(
          Dates.longDate(now),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: planner.mutedText),
        ),
      ],
    );
  }
}
