import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/quick_actions.dart';
import 'package:life_hub/app/shell/sync_status_indicator.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:life_hub/features/reminders/reminder_center.dart';
import 'package:material_ui/material_ui.dart';

/// Top of every section page: the script page title (or the Dashboard's
/// own greeting), any extra buttons, the sync status, the reminder bell
/// and, on medium and wider windows, the global add button. When the page
/// is too narrow for one line (an expanded rail on a medium window), the
/// buttons move to a line of their own under the title.
/// On compact windows the add button is the shell's FAB instead.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.section,
    this.title,
    this.actions = const [],
  });

  final AppSection section;

  /// Replaces the page title (the Dashboard brings its own greeting).
  final Widget? title;

  /// Extra buttons before the sync status.
  final List<Widget> actions;

  /// Narrower than this (the space inside the padding), the buttons go
  /// under the title; with extra [actions], narrower than [oneLineWithActions].
  static const oneLineWidth = 520.0;
  static const oneLineWithActions = 640.0;

  @override
  Widget build(BuildContext context) {
    final compact =
        Breakpoints.of(MediaQuery.sizeOf(context).width) == WindowSize.compact;
    final title =
        this.title ?? ScriptTitle(section.label, level: ScriptTitleLevel.page);
    final buttons = [
      ...actions,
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
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? AppSpacing.md : AppSpacing.lg,
        AppSpacing.md,
        compact ? AppSpacing.md : AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final oneLine = actions.isEmpty
              ? compact || constraints.maxWidth >= oneLineWidth
              : constraints.maxWidth >= oneLineWithActions;
          if (oneLine) {
            return Row(
              children: [
                Expanded(child: title),
                const SizedBox(width: AppSpacing.sm),
                ...buttons,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title,
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: buttons,
              ),
            ],
          );
        },
      ),
    );
  }
}
