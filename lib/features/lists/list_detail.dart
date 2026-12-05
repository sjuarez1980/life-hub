import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/domain/priority.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/lists/domain/list_logic.dart';
import 'package:life_hub/features/lists/list_dialogs.dart';
import 'package:life_hub/features/lists/lists_home.dart';
import 'package:life_hub/features/lists/lists_providers.dart';
import 'package:material_ui/material_ui.dart';

/// What the list menu can do.
enum _ListAction { rename, group, duplicate, saveTemplate, startFromTemplate, archive, delete }

/// One list: fast add, the items (grouped by category or not, drag to
/// reorder), the checked items and their clearing, and the list menu
/// (rename, duplicate, template, archive, delete).
class ListDetail extends ConsumerStatefulWidget {
  const ListDetail({
    required this.listId,
    required this.onOpen,
    required this.onGone,
    this.onBack,
    super.key,
  });

  static const addHint = 'Add an item';
  static const groceryAddHint = 'Add an item, like "2 lb chicken"';
  static const addTooltip = 'Add';
  static const menuTooltip = 'List options';
  static const backTooltip = 'Back to lists';
  static const empty = 'Nothing on this list yet. Type above to add the first item.';
  static const notFound = 'This list is gone.';
  static const clearChecked = 'Clear checked';
  static const dragHandle = 'Drag to reorder';
  static const templateNote = 'This is a template. Start a list from it to use it.';
  static const startList = 'Start a list';
  static const renameTitle = 'Rename list';
  static const templateNameTitle = 'Save as template';
  static const deleteTitle = 'Delete this list?';
  static const deleteMessage = 'The list and everything on it will be deleted on all your devices.';

  static const rename = 'Rename';
  static const groupByCategory = 'Group by category';
  static const duplicate = 'Duplicate';
  static const saveAsTemplate = 'Save as template';
  static const archive = 'Archive';
  static const unarchive = 'Unarchive';
  static const delete = 'Delete list';

  /// "Checked (3)".
  static String checkedHeading(int n) => 'Checked ($n)';

  /// "2 lb", "2", "lb" or null.
  static String? amount(ListItemRecord item) {
    final parts = [item.quantity, item.unit].whereType<String>();
    return parts.isEmpty ? null : parts.join(' ');
  }

  final String listId;

  /// Opens another list (after duplicating or starting from a template).
  final ValueChanged<String> onOpen;

  /// Called when the list is archived or deleted from here.
  final VoidCallback onGone;

  /// Shown as a back button when the list fills the screen.
  final VoidCallback? onBack;

  @override
  ConsumerState<ListDetail> createState() => _ListDetailState();
}

class _ListDetailState extends ConsumerState<ListDetail> {
  final _add = TextEditingController();
  final _addFocus = FocusNode();

  @override
  void dispose() {
    _add.dispose();
    _addFocus.dispose();
    super.dispose();
  }

  /// Adds what was typed and keeps the field (and keyboard) ready for the
  /// next item.
  Future<void> _quickAdd() async {
    final text = _add.text.trim();
    _addFocus.requestFocus();
    if (text.isEmpty) return;
    _add.clear();
    await ref.read(listRepositoryProvider).quickAdd(widget.listId, text);
  }

  void _snack(String message) =>
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(message)));

  Future<void> _act(_ListAction action, ListRecord list) async {
    final lists = ref.read(listRepositoryProvider);
    switch (action) {
      case _ListAction.rename:
        final name = await askForName(context, title: ListDetail.renameTitle, initial: list.name);
        if (name != null) await lists.renameList(list.id, name);
      case _ListAction.group:
        ref
            .read(listGroupingProvider.notifier)
            .set(list.id, !isGrouped(ref.read(listGroupingProvider), list));
      case _ListAction.duplicate:
        final copy = await lists.duplicate(list.id);
        widget.onOpen(copy);
      case _ListAction.saveTemplate:
        final name = await askForName(
          context,
          title: ListDetail.templateNameTitle,
          initial: list.name,
        );
        if (name == null) return;
        await lists.saveAsTemplate(list.id, name: name);
        _snack('Saved "$name" as a template.');
      case _ListAction.startFromTemplate:
        final started = await lists.startFromTemplate(list.id);
        widget.onOpen(started);
      case _ListAction.archive:
        await lists.setArchived(list.id, !list.archived);
        if (!list.archived) {
          _snack('Archived "${list.name}".');
          widget.onGone();
        }
      case _ListAction.delete:
        final yes = await confirmDelete(
          context,
          title: ListDetail.deleteTitle,
          message: ListDetail.deleteMessage,
        );
        if (!yes) return;
        await lists.deleteList(list.id);
        widget.onGone();
    }
  }

  Future<void> _edit(ListItemRecord item, ListRecord list, List<ListItemRecord> all) =>
      showDialog<void>(
        context: context,
        builder: (_) => ListItemEditor(
          item: item,
          grocery: list.listType == ListType.grocery,
          categories: {for (final i in all) ?i.category}.toList()..sort(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(listProvider(widget.listId));
    final items = ref.watch(listItemsProvider(widget.listId));
    final grouping = ref.watch(listGroupingProvider);
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);

    final row = list.value;
    if (row == null) {
      return list.isLoading
          ? const Center(child: CircularProgressIndicator())
          : const Center(
              child: EmptyState(icon: Icons.checklist, message: ListDetail.notFound),
            );
    }
    final grocery = row.listType == ListType.grocery;
    final grouped = isGrouped(grouping, row);
    final all = items.value ?? const <ListItemRecord>[];
    final groups = ListLayout.groups(all, byCategory: grouped, grocery: grocery);
    final checked = ListLayout.checked(all);

    final header = Row(
      children: [
        if (widget.onBack case final back?)
          IconButton(
            tooltip: ListDetail.backTooltip,
            onPressed: back,
            icon: const Icon(Icons.arrow_back),
          ),
        Icon(listTypeIcon(row.listType), color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              row.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge,
            ),
          ),
        ),
        PopupMenuButton<_ListAction>(
          tooltip: ListDetail.menuTooltip,
          onSelected: (a) => unawaited(_act(a, row)),
          itemBuilder: (_) => [
            const PopupMenuItem(value: _ListAction.rename, child: Text(ListDetail.rename)),
            CheckedPopupMenuItem(
              value: _ListAction.group,
              checked: grouped,
              child: const Text(ListDetail.groupByCategory),
            ),
            const PopupMenuItem(value: _ListAction.duplicate, child: Text(ListDetail.duplicate)),
            if (row.isTemplate)
              const PopupMenuItem(
                value: _ListAction.startFromTemplate,
                child: Text(ListDetail.startList),
              )
            else
              const PopupMenuItem(
                value: _ListAction.saveTemplate,
                child: Text(ListDetail.saveAsTemplate),
              ),
            if (!row.isActiveGrocery && !row.isTemplate)
              PopupMenuItem(
                value: _ListAction.archive,
                child: Text(row.archived ? ListDetail.unarchive : ListDetail.archive),
              ),
            if (!row.isActiveGrocery)
              const PopupMenuItem(value: _ListAction.delete, child: Text(ListDetail.delete)),
          ],
        ),
      ],
    );

    final addField = TextField(
      controller: _add,
      focusNode: _addFocus,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.send,
      decoration: InputDecoration(
        hintText: grocery ? ListDetail.groceryAddHint : ListDetail.addHint,
        prefixIcon: const Icon(Icons.add),
        suffixIcon: IconButton(
          tooltip: ListDetail.addTooltip,
          icon: const Icon(Icons.keyboard_return),
          onPressed: () => unawaited(_quickAdd()),
        ),
      ),
      onSubmitted: (_) => unawaited(_quickAdd()),
      // Enter adds the item without closing the keyboard.
      onEditingComplete: () {},
    );

    Widget itemRow(ListItemRecord item, {int? index}) => _ItemRow(
      key: ValueKey('item-${item.id}'),
      item: item,
      showCategory: !grouped,
      dragIndex: index,
      onChecked: (v) => unawaited(ref.read(listRepositoryProvider).setChecked(item.id, v)),
      onTap: () => unawaited(_edit(item, row, all)),
    );

    final slivers = <Widget>[
      if (row.isTemplate)
        SliverToBoxAdapter(
          child: Card(
            color: planner.sand,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(ListDetail.templateNote),
                  FilledButton.icon(
                    onPressed: () => unawaited(_act(_ListAction.startFromTemplate, row)),
                    icon: const Icon(Icons.playlist_add),
                    label: const Text(ListDetail.startList),
                  ),
                ],
              ),
            ),
          ),
        ),
      if (items.hasValue && all.isEmpty)
        const SliverToBoxAdapter(
          child: EmptyState(icon: Icons.playlist_add, message: ListDetail.empty),
        ),
      for (final group in groups) ...[
        if (group.name case final name?)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
              child: Semantics(
                header: true,
                child: Text(
                  name,
                  style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
                ),
              ),
            ),
          ),
        SliverReorderableList(
          itemCount: group.items.length,
          itemBuilder: (context, i) => itemRow(group.items[i], index: i),
          onReorderItem: (from, to) {
            final ids = [for (final i in group.items) i.id];
            final target = dropTarget(ids, from, to);
            if (target == null) return;
            unawaited(
              ref
                  .read(listRepositoryProvider)
                  .moveItem(ids[from], afterId: target.afterId, beforeId: target.beforeId),
            );
          },
        ),
      ],
      if (checked.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      ListDetail.checkedHeading(checked.length),
                      style: theme.textTheme.titleSmall?.copyWith(color: planner.mutedText),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      unawaited(ref.read(listRepositoryProvider).clearChecked(widget.listId)),
                  icon: const Icon(Icons.clear_all),
                  label: const Text(ListDetail.clearChecked),
                ),
              ],
            ),
          ),
        ),
        SliverList.list(children: [for (final item in checked) itemRow(item)]),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: AppSpacing.sm),
        addField,
        const SizedBox(height: AppSpacing.sm),
        Expanded(child: CustomScrollView(slivers: slivers)),
      ],
    );
  }
}

/// The dot for an item's priority; none for no priority.
Priority? dotFor(TaskPriority p) => switch (p) {
  TaskPriority.none => null,
  TaskPriority.low => Priority.low,
  TaskPriority.medium => Priority.medium,
  TaskPriority.high => Priority.high,
};

/// One item: checkbox, name and details, priority, and (while unchecked)
/// a drag handle. Tapping opens the item editor. On touch screens a long
/// press anywhere on the row also drags it.
class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.showCategory,
    required this.onChecked,
    required this.onTap,
    this.dragIndex,
    super.key,
  });

  final ListItemRecord item;
  final bool showCategory;
  final ValueChanged<bool> onChecked;
  final VoidCallback onTap;

  /// The row's place in its reorderable group; null when it can't move.
  final int? dragIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final details = [
      ?ListDetail.amount(item),
      if (showCategory) ?item.category,
      if (item.dueDate case final due?) 'Due ${EditorFormat.date(due)}',
      ?item.notes?.split('\n').first,
    ];
    final dot = dotFor(item.priority);
    final index = dragIndex;

    Widget row = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Row(
            children: [
              Checkbox(value: item.checked, onChanged: (v) => onChecked(v ?? false)),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          decoration: item.checked ? TextDecoration.lineThrough : null,
                          color: item.checked ? planner.mutedText : null,
                        ),
                      ),
                      if (details.isNotEmpty)
                        Text(
                          details.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(color: planner.mutedText),
                        ),
                    ],
                  ),
                ),
              ),
              if (dot != null) ...[const SizedBox(width: AppSpacing.sm), PriorityDot(dot)],
              if (index != null)
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    child: Icon(Icons.drag_handle, semanticLabel: ListDetail.dragHandle),
                  ),
                )
              else
                const SizedBox(width: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (index != null) row = ReorderableDelayedDragStartListener(index: index, child: row);
    return row;
  }
}
