import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/section_header.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/lists/lists_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The icon for a list type.
IconData listTypeIcon(ListType type) => switch (type) {
  ListType.grocery => Icons.shopping_basket_outlined,
  ListType.todo => Icons.checklist,
  ListType.packing => Icons.luggage_outlined,
  ListType.shopping => Icons.shopping_bag_outlined,
  ListType.giftIdeas => Icons.card_giftcard,
  ListType.schoolSupplies => Icons.backpack_outlined,
  ListType.homeProjects => Icons.handyman_outlined,
  ListType.travel => Icons.flight_outlined,
  ListType.errands => Icons.directions_car_outlined,
  ListType.custom => Icons.list_alt,
  ListType.outingIdeas => Icons.park_outlined,
};

/// The Lists home: the lists, templates or archive, grouped by type.
/// Tapping a list calls [onOpen].
class ListsHome extends ConsumerWidget {
  const ListsHome({required this.onOpen, required this.onNew, this.selectedId, super.key});

  static const newList = 'New list';
  static const newTemplate = 'New template';
  static const noLists = 'No lists yet. Make one for groceries, packing, errands or anything.';
  static const noTemplates = 'No templates yet. Save a list as a template to start from it again.';
  static const noArchived = 'No archived lists.';
  static const groceryNote = 'Recipes and the dashboard add here';
  static const activeGrocery = 'Active grocery list';

  /// Below this width the shelf row has no room for the button label.
  static const _roomyWidth = 440.0;

  /// "3 to get · 2 checked", "All 4 checked", "No items".
  static String countLabel(ListSummary s) {
    if (s.itemCount == 0) return 'No items';
    if (s.openCount == 0) return 'All ${s.itemCount} checked';
    final open = '${s.openCount} to go';
    return s.checkedCount == 0 ? open : '$open · ${s.checkedCount} checked';
  }

  final ValueChanged<String> onOpen;

  /// Called to make a new list (or template, on the templates shelf).
  final VoidCallback onNew;

  /// The list open beside the home (expanded layout).
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shelf = ref.watch(listShelfProvider);
    // The grocery list exists from the first visit, so it is always here.
    ref.watch(activeGroceryListProvider);
    final summaries = ref.watch(listSummariesProvider);
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final newLabel = shelf == ListShelf.templates ? newTemplate : newList;
    final canAdd = shelf != ListShelf.archived;

    final body = summaries.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Lists could not load: $e')),
      data: (rows) {
        if (rows.isEmpty) {
          return SingleChildScrollView(
            child: EmptyState(
              icon: switch (shelf) {
                ListShelf.lists => Icons.checklist,
                ListShelf.templates => Icons.content_copy_outlined,
                ListShelf.archived => Icons.inventory_2_outlined,
              },
              message: switch (shelf) {
                ListShelf.lists => noLists,
                ListShelf.templates => noTemplates,
                ListShelf.archived => noArchived,
              },
              actionLabel: canAdd ? newLabel : null,
              onAction: canAdd ? onNew : null,
            ),
          );
        }
        final byType = <ListType, List<ListSummary>>{};
        for (final s in rows) {
          (byType[s.list.listType] ??= []).add(s);
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            for (final type in ListType.values)
              if (byType[type] case final group?) ...[
                SectionHeader(type.label),
                for (final s in group)
                  ListTile(
                    key: ValueKey('list-${s.list.id}'),
                    selected: s.list.id == selectedId,
                    selectedTileColor: planner.blush,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.sm)),
                    leading: Icon(listTypeIcon(type)),
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            s.list.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        if (s.list.isActiveGrocery) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            Icons.star,
                            size: AppSizes.iconSm,
                            color: theme.colorScheme.primary,
                            semanticLabel: activeGrocery,
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text(
                      s.list.isActiveGrocery ? '${countLabel(s)} · $groceryNote' : countLabel(s),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => onOpen(s.list.id),
                  ),
              ],
          ],
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < _roomyWidth;
            return Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<ListShelf>(
                        showSelectedIcon: false,
                        segments: [
                          for (final s in ListShelf.values)
                            ButtonSegment(value: s, label: Text(s.label)),
                        ],
                        selected: {shelf},
                        onSelectionChanged: (s) =>
                            ref.read(listShelfProvider.notifier).show(s.first),
                      ),
                    ),
                  ),
                ),
                if (canAdd)
                  if (narrow)
                    IconButton(tooltip: newLabel, onPressed: onNew, icon: const Icon(Icons.add))
                  else
                    TextButton.icon(
                      onPressed: onNew,
                      icon: const Icon(Icons.add),
                      label: Text(newLabel),
                    ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(child: body),
      ],
    );
  }
}
