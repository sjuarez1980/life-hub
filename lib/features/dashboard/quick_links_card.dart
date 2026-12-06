import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/dashboard/dashboard_providers.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// A place a Quick Link can open.
typedef LinkDestination = ({String label, String target});

/// Everyday lists, for Quick Link destinations.
final quickLinkListsProvider = StreamProvider.autoDispose<List<ListRecord>>(
  (ref) => ref.watch(listRepositoryProvider).watchLists(),
);

/// Every section, then every everyday list.
final linkDestinationsProvider = Provider.autoDispose<List<LinkDestination>>(
  (ref) => [
    for (final s in AppSection.values)
      if (s != AppSection.dashboard) (label: s.label, target: s.path),
    for (final l in ref.watch(quickLinkListsProvider).value ?? const <ListRecord>[])
      (label: 'List: ${l.name}', target: '${AppSection.lists.path}/${l.id}'),
  ],
);

/// Shortcuts to the pages the person uses most: tap to open; Edit to add,
/// rename, reorder, change or remove them.
class QuickLinksCard extends ConsumerWidget {
  const QuickLinksCard({super.key});

  static const empty = 'Add shortcuts to the pages you use most.';
  static const editLabel = 'Edit';
  static const addLabel = 'Add link';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(dashboardSettingsProvider).dashboardLayout.quickLinks;
    return PlannerCard(
      title: 'Quick Links',
      icon: Icons.link,
      action: PlannerCardAction(
        label: editLabel,
        onPressed: () => showDialog<void>(context: context, builder: (_) => const QuickLinksEditor()),
      ),
      child: links.isEmpty
          ? EmptyState(
              icon: Icons.link,
              message: empty,
              actionLabel: addLabel,
              onAction: () => addQuickLink(context, ref),
            )
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [for (final l in links) _LinkTile(link: l)],
            ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({required this.link});

  final QuickLink link;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    return SizedBox(
      width: AppSizes.quickLinkTile,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: () => context.go(link.target),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            children: [
              CircleAvatar(
                radius: AppSizes.iconLg * 0.8,
                backgroundColor: planner.blush,
                child: Icon(QuickLinkIcons.of(link.icon), color: planner.onHighlight),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                link.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for a new link and adds it at the end.
Future<void> addQuickLink(BuildContext context, WidgetRef ref) async {
  final link = await showDialog<QuickLink>(
    context: context,
    builder: (_) => const QuickLinkDialog(),
  );
  if (link == null) return;
  await ref
      .read(userSettingsRepositoryProvider)
      .updateDashboardLayout((l) => l.withQuickLinks([...l.quickLinks, link]));
}

/// The Quick Links in order: drag to reorder, edit or remove each, add
/// more. Changes are saved as they are made.
class QuickLinksEditor extends ConsumerWidget {
  const QuickLinksEditor({super.key});

  static const title = 'Edit Quick Links';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(dashboardSettingsProvider).dashboardLayout.quickLinks;
    final destinations = ref.watch(linkDestinationsProvider);
    final repository = ref.watch(userSettingsRepositoryProvider);
    String where(String target) =>
        destinations.where((d) => d.target == target).firstOrNull?.label ?? target;
    Future<void> save(List<QuickLink> next) =>
        repository.updateDashboardLayout((l) => l.withQuickLinks(next));
    final full = links.length >= DashboardLayout.maxQuickLinks;
    return AlertDialog(
      title: const Text(title),
      content: SizedBox(
        width: AppSizes.readableWidth,
        child: links.isEmpty
            ? const Text(QuickLinksCard.empty)
            : ReorderableListView(
                shrinkWrap: true,
                buildDefaultDragHandles: false,
                onReorderItem: (from, to) {
                  final next = [...links];
                  next.insert(to, next.removeAt(from));
                  save(next);
                },
                children: [
                  for (final (i, l) in links.indexed)
                    ListTile(
                      key: ValueKey(l.id),
                      contentPadding: EdgeInsets.zero,
                      leading: ReorderableDragStartListener(
                        index: i,
                        child: const Icon(Icons.drag_handle),
                      ),
                      title: Row(
                        children: [
                          Icon(QuickLinkIcons.of(l.icon), size: AppSizes.iconSm),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(child: Text(l.label, overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                      subtitle: Text(where(l.target)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit ${l.label}',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () async {
                              final changed = await showDialog<QuickLink>(
                                context: context,
                                builder: (_) => QuickLinkDialog(link: l),
                              );
                              if (changed != null) {
                                await save([for (final x in links) x.id == l.id ? changed : x]);
                              }
                            },
                          ),
                          IconButton(
                            tooltip: 'Remove ${l.label}',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => save([
                              for (final x in links)
                                if (x.id != l.id) x,
                            ]),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton.icon(
          onPressed: full ? null : () => addQuickLink(context, ref),
          icon: const Icon(Icons.add),
          label: const Text(QuickLinksCard.addLabel),
        ),
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
      ],
    );
  }
}

/// Makes or changes one Quick Link: its name, icon and destination.
/// Returns the link, or null when cancelled.
class QuickLinkDialog extends ConsumerStatefulWidget {
  const QuickLinkDialog({super.key, this.link});

  final QuickLink? link;

  static const nameLabel = 'Name';
  static const destinationLabel = 'Opens';

  @override
  ConsumerState<QuickLinkDialog> createState() => _QuickLinkDialogState();
}

class _QuickLinkDialogState extends ConsumerState<QuickLinkDialog> {
  late final _name = TextEditingController(text: widget.link?.label ?? '');
  late String _icon = widget.link?.icon ?? QuickLinkIcons.fallback;
  late String? _target = widget.link?.target;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = ref.watch(linkDestinationsProvider);
    final target = _target;
    final ready = _name.text.trim().isNotEmpty && target != null;
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(widget.link == null ? 'Add a link' : 'Edit link'),
      content: SizedBox(
        width: AppSizes.readableWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: destinations.any((d) => d.target == target) ? target : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: QuickLinkDialog.destinationLabel),
                items: [
                  for (final d in destinations)
                    DropdownMenuItem(value: d.target, child: Text(d.label)),
                ],
                onChanged: (value) => setState(() {
                  _target = value;
                  // Name it after the destination unless a name was typed.
                  if (_name.text.trim().isEmpty && value != null) {
                    final label = destinations.firstWhere((d) => d.target == value).label;
                    _name.text = label.startsWith('List: ') ? label.substring(6) : label;
                  }
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _name,
                maxLength: QuickLink.maxLabel,
                decoration: const InputDecoration(labelText: QuickLinkDialog.nameLabel),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Icon', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final MapEntry(:key, :value) in QuickLinkIcons.all.entries)
                    IconButton(
                      tooltip: 'Icon: $key',
                      isSelected: key == _icon,
                      style: IconButton.styleFrom(
                        backgroundColor: key == _icon ? scheme.primaryContainer : null,
                      ),
                      onPressed: () => setState(() => _icon = key),
                      icon: Icon(value),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: !ready
              ? null
              : () => Navigator.of(context).pop(
                  QuickLink(
                    id: widget.link?.id ?? newLocalId(),
                    label: _name.text.trim(),
                    icon: _icon,
                    target: target,
                  ),
                ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
