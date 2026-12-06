import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';
import 'package:life_hub/features/household/inventory_views.dart';
import 'package:life_hub/features/household/maintenance_views.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/reminders/reminder_providers.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The bell in every page header: opens the reminder center. The badge
/// counts overdue tasks and maintenance.
class ReminderBell extends ConsumerWidget {
  const ReminderBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overdue = ref.watch(reminderCenterProvider).value?.overdueCount ?? 0;
    return IconButton(
      tooltip: overdue == 0 ? 'Reminders' : 'Reminders, $overdue overdue',
      onPressed: () => showReminderCenter(context),
      icon: Badge(
        isLabelVisible: overdue > 0,
        label: Text('$overdue'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

/// Opens the reminder center: full screen on compact windows, a dialog on
/// wider ones.
Future<void> showReminderCenter(BuildContext context) {
  final compact = Breakpoints.of(MediaQuery.sizeOf(context).width) == WindowSize.compact;
  return showDialog<void>(
    context: context,
    builder: (context) => compact
        ? const Dialog.fullscreen(child: ReminderCenter())
        : Dialog(
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSizes.dialogMinWidth,
                maxWidth: AppSizes.dialogMaxWidth,
                maxHeight: AppSizes.reminderCenterHeight,
              ),
              child: const ReminderCenter(),
            ),
          ),
  );
}

/// Overdue tasks and the reminders coming up in the next week, on every
/// platform (on the web this is where reminders show).
class ReminderCenter extends ConsumerWidget {
  const ReminderCenter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(reminderCenterProvider);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(child: Text('Reminders', style: textTheme.titleLarge)),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: ReminderPermissionBanner(),
        ),
        Flexible(
          child: switch (data) {
            AsyncData(:final value) => _Lists(data: value),
            AsyncError() => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text("Reminders couldn't be loaded."),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ),
      ],
    );
  }
}

class _Lists extends ConsumerWidget {
  const _Lists({required this.data});

  final ReminderCenterData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (data.overdueCount == 0 && data.upcoming.isEmpty && data.warrantiesEnding.isEmpty) {
      return const EmptyState(
        icon: Icons.notifications_none,
        message:
            'Nothing coming up this week. Reminders you add to tasks and '
            'events show here.',
      );
    }
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      children: [
        if (data.overdueCount > 0) ...[
          _Heading('Overdue (${data.overdueCount})'),
          for (final o in data.overdue)
            ListTile(
              leading: Icon(
                Icons.warning_amber_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(o.task.title),
              subtitle: Text(_overdueText(o)),
              onTap: () => _openTask(context, ref, o.task.id),
            ),
          for (final item in data.overdueMaintenance)
            ListTile(
              leading: Icon(
                Icons.home_repair_service_outlined,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(item.name),
              subtitle: Text('Was due ${EditorFormat.date(item.nextDue!)}'),
              onTap: () => _goTo(context, maintenancePath(item.id)),
            ),
        ],
        if (data.warrantiesEnding.isNotEmpty) ...[
          _Heading('Warranties ending (${data.warrantiesEnding.length})'),
          for (final item in data.warrantiesEnding)
            ListTile(
              leading: Icon(_icon(ReminderKind.warranty)),
              title: Text(item.name),
              subtitle: Text(warrantyLabel(item.warrantyEnd!, ref.watch(todayProvider))),
              onTap: () => _goTo(context, inventoryListPath),
            ),
        ],
        if (data.upcoming.isNotEmpty) ...[
          const _Heading('Coming up'),
          for (final r in data.upcoming)
            ListTile(
              leading: Icon(_icon(r.kind)),
              title: Text(r.title),
              subtitle: Text(r.body),
              trailing: r.sourceId == null
                  ? null
                  : Text(
                      'Reminder ${ReminderPlanner.clock(r.at)}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: PlannerColors.of(context).mutedText),
                    ),
              onTap: r.sourceId == null ? null : () => _openItem(context, ref, r),
            ),
        ],
      ],
    );
  }

  static String _overdueText(OverdueTask o) {
    final day = o.task.dueDate!;
    final time = o.task.dueTime;
    return time == null
        ? 'Was due ${EditorFormat.date(day)}'
        : 'Was due ${EditorFormat.date(day)} at ${ReminderPlanner.clock(o.due)}';
  }

  static IconData _icon(ReminderKind kind) => switch (kind) {
    ReminderKind.task => Icons.check_circle_outline,
    ReminderKind.event => Icons.event,
    ReminderKind.appointment => Icons.event_available,
    ReminderKind.bill => Icons.receipt_long,
    ReminderKind.habit => Icons.repeat,
    ReminderKind.birthday => Icons.cake_outlined,
    ReminderKind.maintenance => Icons.home_repair_service_outlined,
    ReminderKind.warranty => Icons.verified_user_outlined,
    ReminderKind.dailyPlanning => Icons.today,
    ReminderKind.weeklyPlanning => Icons.view_week,
  };

  /// Closes the reminder center, then opens [path].
  void _goTo(BuildContext context, String path) {
    final router = GoRouter.of(context);
    unawaited(Navigator.of(context).maybePop());
    router.go(path);
  }

  void _openTask(BuildContext context, WidgetRef ref, String id) {
    final task = ref.read(allTasksProvider).value?.where((t) => t.id == id).firstOrNull;
    if (task != null) unawaited(showTaskEditor(context, task: task));
  }

  void _openItem(BuildContext context, WidgetRef ref, PlannedReminder r) {
    if (r.kind == ReminderKind.task) return _openTask(context, ref, r.sourceId!);
    if (r.kind == ReminderKind.birthday) {
      return _goTo(context, '${AppSection.family.path}/${r.sourceId}');
    }
    if (r.kind == ReminderKind.maintenance) return _goTo(context, maintenancePath(r.sourceId!));
    if (r.kind == ReminderKind.warranty) return _goTo(context, inventoryListPath);
    final event = ref.read(allEventsProvider).value?.where((e) => e.id == r.sourceId).firstOrNull;
    if (event != null) {
      unawaited(showEventEditor(context, event: event, occurrenceDate: r.occurrenceDate));
    }
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: PlannerColors.of(context).mutedText),
    ),
  );
}

/// Explains reminders before Android asks. Returns true for Continue.
Future<bool> showReminderExplanation(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined),
        title: const Text('Turn on reminders?'),
        content: const Text(
          'The Life Hub can remind you about tasks and events at the time '
          'you choose, even when the app is closed.\n\n'
          'Android will ask whether to allow notifications, and then '
          'whether reminders may ring at the exact minute. You can change '
          'this later in Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    ) ??
    false;

/// The explanation, then Android's own question. Says so when the answer
/// is no.
Future<ReminderPermission> turnOnReminders(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(reminderPermissionProvider.notifier);
  if (!await showReminderExplanation(context)) {
    await controller.notNow();
    return ref.read(reminderPermissionProvider).value ?? ReminderPermission.denied;
  }
  final result = await controller.request();
  if (result == ReminderPermission.denied && context.mounted) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text(deniedMessage)));
  }
  return result;
}

/// Shown when notifications are turned off.
const deniedMessage =
    "Reminders are off, so they'll only show in the reminder center. To get "
    "them on your phone, allow notifications for The Life Hub in the phone's "
    'settings.';

/// Whether reminders reach this device, with a way to turn them on. Shows
/// nothing when everything is on.
class ReminderPermissionBanner extends ConsumerWidget {
  const ReminderPermissionBanner({super.key, this.showWhenOn = false});

  /// Also say so when reminders are fully on (Settings does).
  final bool showWhenOn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permission = ref.watch(reminderPermissionProvider).value;
    final exact = ref.watch(exactRemindersProvider).value ?? true;
    final (
      IconData icon,
      String text,
      String? action,
      VoidCallback? onAction,
    ) = switch (permission) {
      null => (Icons.hourglass_empty, '', null, null),
      ReminderPermission.unsupported => (
        Icons.info_outline,
        'Reminders show here while the app is open. Phone notifications '
            'work in the Android app.',
        null,
        null,
      ),
      ReminderPermission.notAsked => (
        Icons.notifications_off_outlined,
        'Phone reminders are not turned on yet.',
        'Turn on',
        () => unawaited(turnOnReminders(context, ref)),
      ),
      ReminderPermission.denied => (
        Icons.notifications_off_outlined,
        deniedMessage,
        'Try again',
        () => unawaited(ref.read(reminderPermissionProvider.notifier).request()),
      ),
      ReminderPermission.granted when !exact => (
        Icons.schedule,
        'Reminders may arrive a few minutes late to save battery.',
        'Allow exact timing',
        () async {
          await ref.read(reminderSchedulerProvider).requestExact();
          await ref.read(reminderPermissionProvider.notifier).refresh();
        },
      ),
      ReminderPermission.granted => (
        Icons.notifications_active_outlined,
        'Phone reminders are on.',
        null,
        null,
      ),
    };
    final hidden =
        permission == null || (permission == ReminderPermission.granted && exact && !showWhenOn);
    if (hidden) return const SizedBox.shrink();
    final planner = PlannerColors.of(context);
    return Card(
      color: planner.sand,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: planner.onHighlight),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: planner.onHighlight),
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: AppSpacing.sm),
              TextButton(onPressed: onAction, child: Text(action)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Explains and asks for reminder permission once, the first time there
/// are reminders to schedule and nobody has been asked yet. Sits inside
/// the app's navigator so it can show the dialog.
class ReminderPermissionPrompt extends ConsumerStatefulWidget {
  const ReminderPermissionPrompt({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderPermissionPrompt> createState() => _ReminderPermissionPromptState();
}

class _ReminderPermissionPromptState extends ConsumerState<ReminderPermissionPrompt> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    if (!ref.read(reminderSchedulerProvider).supported) return;
    ref.listenManual(reminderPermissionProvider, (_, _) => _check(), fireImmediately: true);
    ref.listenManual(scheduledRemindersProvider, (_, _) => _check(), fireImmediately: true);
  }

  void _check() {
    if (_shown) return;
    if (ref.read(reminderPermissionProvider).value != ReminderPermission.notAsked) return;
    final plan = ref.read(scheduledRemindersProvider).value ?? const [];
    // Planning prompts alone don't count: the person turned those on in
    // Settings, which has its own Turn on button.
    if (!plan.any((r) => r.sourceId != null)) return;
    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(turnOnReminders(context, ref));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
