import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/dashboard/dashboard_providers.dart';
import 'package:life_hub/features/dashboard/domain/dashboard_layout.dart';
import 'package:life_hub/features/family/widgets/family_hub_settings.dart';
import 'package:material_ui/material_ui.dart';

/// The header button that opens [CustomizeDashboardDialog].
class CustomizeButton extends StatelessWidget {
  const CustomizeButton({super.key});

  static const tooltip = 'Customize Dashboard';

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: () =>
        showDialog<void>(context: context, builder: (_) => const CustomizeDashboardDialog()),
    icon: const Icon(Icons.tune),
  );
}

/// Customize mode: show or hide each card and drag them into order. Saved
/// to the account's settings as each change is made, so every device shows
/// the same Dashboard.
class CustomizeDashboardDialog extends ConsumerWidget {
  const CustomizeDashboardDialog({super.key});

  static const title = 'Customize Dashboard';
  static const resetLabel = 'Reset';
  static const note =
      'Drag to reorder. The summary counts stay at the top; the Workout card '
      'comes with Fitness.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(dashboardSettingsProvider).dashboardLayout;
    final repository = ref.watch(userSettingsRepositoryProvider);
    return AlertDialog(
      title: const Text(title),
      content: SizedBox(
        width: AppSizes.readableWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(note, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ReorderableListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      onReorderItem: (from, to) =>
                          repository.updateDashboardLayout((l) => l.moveCard(from, to)),
                      children: [
                        for (final (i, card) in layout.order.indexed)
                          SwitchListTile(
                            key: ValueKey(card),
                            contentPadding: EdgeInsets.zero,
                            secondary: ReorderableDragStartListener(
                              index: i,
                              child: Icon(Icons.drag_handle, semanticLabel: 'Move ${card.label}'),
                            ),
                            title: Text(card.label),
                            value: layout.isVisible(card),
                            onChanged: (on) =>
                                repository.updateDashboardLayout((l) => l.withVisible(card, on)),
                          ),
                      ],
                    ),
                    if (layout.isVisible(DashboardCard.family)) ...[
                      const Divider(height: AppSpacing.lg),
                      const FamilyHubSettings(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => repository.updateDashboardLayout((l) => l.resetCards()),
          child: const Text(resetLabel),
        ),
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
      ],
    );
  }
}
