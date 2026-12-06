import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/lists/lists_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The project's materials: a checklist kept as a list in Lists (type home
/// projects), so it is one list, never a copy.
class ProjectMaterialsCard extends ConsumerStatefulWidget {
  const ProjectMaterialsCard({required this.project, super.key});

  final HomeProjectRecord project;

  static const title = 'Materials';
  static const startLabel = 'Start materials list';
  static const openLabel = 'Open in Lists';
  static const addHint = 'Add material';
  static const empty = 'Keep the paint, lumber and hardware to buy in one list.';

  @override
  ConsumerState<ProjectMaterialsCard> createState() => _ProjectMaterialsCardState();
}

class _ProjectMaterialsCardState extends ConsumerState<ProjectMaterialsCard> {
  final _add = TextEditingController();

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _addItem(String listId) async {
    final text = _add.text.trim();
    if (text.isEmpty) return;
    _add.clear();
    await ref.read(listRepositoryProvider).quickAdd(listId, text);
  }

  @override
  Widget build(BuildContext context) {
    final listId = widget.project.materialsListId;
    final list = listId == null ? null : ref.watch(listProvider(listId)).value;
    if (listId == null || list == null) {
      return PlannerCard(
        title: ProjectMaterialsCard.title,
        icon: Icons.shopping_cart_outlined,
        action: PlannerCardAction(
          label: ProjectMaterialsCard.startLabel,
          onPressed: () =>
              unawaited(ref.read(homeProjectRepositoryProvider).materialsList(widget.project.id)),
        ),
        child: const Text(ProjectMaterialsCard.empty),
      );
    }
    final items = ref.watch(listItemsProvider(listId)).value ?? const <ListItemRecord>[];
    final lists = ref.read(listRepositoryProvider);
    final muted = PlannerColors.of(context).mutedText;
    return PlannerCard(
      title: ProjectMaterialsCard.title,
      icon: Icons.shopping_cart_outlined,
      action: PlannerCardAction(
        label: ProjectMaterialsCard.openLabel,
        onPressed: () => context.go('${AppSection.lists.path}/$listId'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: item.checked,
              title: Text(
                [if ((item.quantity ?? '').isNotEmpty) item.quantity!, item.name].join(' '),
                style: item.checked
                    ? TextStyle(decoration: TextDecoration.lineThrough, color: muted)
                    : null,
              ),
              onChanged: (on) => unawaited(lists.setChecked(item.id, on ?? false)),
            ),
          TextField(
            controller: _add,
            decoration: InputDecoration(
              hintText: ProjectMaterialsCard.addHint,
              suffixIcon: IconButton(
                tooltip: ProjectMaterialsCard.addHint,
                icon: const Icon(Icons.add),
                onPressed: () => unawaited(_addItem(listId)),
              ),
            ),
            onSubmitted: (_) => unawaited(_addItem(listId)),
          ),
        ],
      ),
    );
  }
}

/// Spending against the budget: connected when Finances arrives (Phase 3).
/// Shows the budget estimate, never made-up spending.
class ProjectSpendingCard extends StatelessWidget {
  const ProjectSpendingCard({required this.project, super.key});

  final HomeProjectRecord project;

  static const title = 'Spending';
  static const later = 'Spending will show here once Finances is ready.';

  @override
  Widget build(BuildContext context) {
    final budget = project.budgetCents;
    return PlannerCard(
      title: title,
      icon: Icons.payments_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(budget == null ? 'No budget estimate' : 'Budget ${formatCents(budget)}'),
          Text(later, style: TextStyle(color: PlannerColors.of(context).mutedText)),
        ],
      ),
    );
  }
}
