import 'package:life_hub/app/sync_scope.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/sync/sync_status.dart';
import 'package:material_ui/material_ui.dart';

/// The small sync status in the page header: synced, syncing, offline, a
/// problem (tap to retry), or "On this device only". Icon only when
/// [compact]; the words are always in the tooltip and for screen readers.
class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key, this.compact = false});

  final bool compact;

  static const deviceOnlyLabel = 'On this device only';
  static const syncedLabel = 'Synced';
  static const syncingLabel = 'Syncing';
  static const offlineLabel = 'Offline';
  static const errorLabel = 'Sync problem';

  static const offlineHelp =
      "Changes are saved on this phone and will sync when you're back online.";
  static const deviceOnlyHelp =
      'Your planner is stored only on this device.';

  @override
  Widget build(BuildContext context) {
    final sync = SyncScope.of(context);
    final status = sync.status;
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;

    final (IconData? icon, String label, String help, Color color) =
        switch (status.phase) {
          SyncPhase.idle => (null, '', '', muted),
          SyncPhase.deviceOnly => (
            Icons.smartphone_outlined,
            deviceOnlyLabel,
            deviceOnlyHelp,
            muted,
          ),
          SyncPhase.synced => (
            Icons.cloud_done_outlined,
            syncedLabel,
            'Everything is saved on your server.',
            muted,
          ),
          SyncPhase.syncing => (null, syncingLabel, 'Syncing with your server.', muted),
          SyncPhase.offline => (
            Icons.cloud_off_outlined,
            offlineLabel,
            status.pending > 0
                ? '$offlineHelp ${_changes(status.pending)} waiting.'
                : offlineHelp,
            muted,
          ),
          SyncPhase.error => (
            Icons.sync_problem_outlined,
            errorLabel,
            '${status.message ?? "Couldn't sync."} Tap to try again.',
            theme.colorScheme.error,
          ),
        };
    if (status.phase == SyncPhase.idle) return const SizedBox.shrink();

    final glyph = status.phase == SyncPhase.syncing
        ? SizedBox.square(
            dimension: AppSizes.iconSm,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          )
        : Icon(icon, size: AppSizes.icon - AppSpacing.xs, color: color);

    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          glyph,
          if (!compact) ...[
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: color),
            ),
          ],
        ],
      ),
    );

    final error = status.phase == SyncPhase.error;
    return Tooltip(
      message: help,
      child: Semantics(
        label: '$label. $help',
        button: error,
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.minTouchTarget,
            minWidth: AppSizes.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: error
                ? InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    onTap: () => sync.syncNow(retryFailed: true),
                    child: content,
                  )
                : content,
          ),
        ),
      ),
    );
  }

  static String _changes(int n) => n == 1 ? '1 change' : '$n changes';
}
