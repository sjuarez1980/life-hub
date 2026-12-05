import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Names and icons for each kind of link.
extension NoteLinkTypeLabels on NoteLinkType {
  String get label => switch (this) {
    NoteLinkType.task => 'Task',
    NoteLinkType.event => 'Event',
    NoteLinkType.project => 'Project',
    NoteLinkType.recipe => 'Recipe',
  };

  IconData get icon => switch (this) {
    NoteLinkType.task => Icons.check_box_outlined,
    NoteLinkType.event => Icons.event_outlined,
    NoteLinkType.project => Icons.folder_outlined,
    NoteLinkType.recipe => Icons.restaurant_menu,
  };

  /// Projects and recipes arrive in later phases.
  bool get available => this == NoteLinkType.task || this == NoteLinkType.event;
}

/// The note's links: a chip for each linked record (tap to open it) and a
/// button to add one.
class NoteLinksView extends ConsumerWidget {
  const NoteLinksView({required this.note, super.key});

  static const title = 'Linked to';
  static const add = 'Link to…';
  static const none = 'Not linked to anything yet.';

  /// "Deleted task" for a link whose record is gone.
  static String missing(NoteLinkType type) =>
      'Deleted ${type.label.toLowerCase()}';

  /// "Remove link: Call the plumber".
  static String remove(String title) => 'Remove link: $title';

  final NoteRecord note;

  Future<void> _open(BuildContext context, WidgetRef ref, NoteLink link) async {
    switch (link.type) {
      case NoteLinkType.task:
        final task = await ref.read(taskRepositoryProvider).find(link.id);
        if (task != null && context.mounted) {
          await showTaskEditor(context, task: task);
        }
      case NoteLinkType.event:
        final event = await ref.read(eventRepositoryProvider).find(link.id);
        if (event != null && context.mounted) {
          await showEventEditor(context, event: event);
        }
      case NoteLinkType.project:
      case NoteLinkType.recipe:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final repo = ref.read(noteRepositoryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
            TextButton.icon(
              onPressed: () async {
                final link = await showDialog<NoteLink>(
                  context: context,
                  builder: (_) => LinkPickerDialog(existing: note.links),
                );
                if (link != null) await repo.addLink(note.id, link);
              },
              icon: const Icon(Icons.link),
              label: const Text(add),
            ),
          ],
        ),
        if (note.links.isEmpty)
          Text(
            none,
            style: theme.textTheme.bodySmall?.copyWith(
              color: planner.mutedText,
            ),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final link in note.links)
                Consumer(
                  builder: (context, ref, _) {
                    final title =
                        ref.watch(noteLinkTitleProvider(link)).value ??
                        missing(link.type);
                    return InputChip(
                      avatar: Icon(link.type.icon),
                      label: Text(title, overflow: TextOverflow.ellipsis),
                      onPressed: () => _open(context, ref, link),
                      onDeleted: () => repo.removeLink(note.id, link),
                      deleteButtonTooltipMessage: remove(title),
                    );
                  },
                ),
            ],
          ),
      ],
    );
  }
}

/// Picks a task or event to link (projects and recipes come later).
class LinkPickerDialog extends ConsumerStatefulWidget {
  const LinkPickerDialog({this.existing = const [], super.key});

  static const title = 'Link to…';
  static const searchHint = 'Search';
  static const later = 'This section arrives in a later step.';
  static const noTasks = 'No tasks to link.';
  static const noEvents = 'No events to link.';

  /// Already linked; shown ticked and not offered again.
  final List<NoteLink> existing;

  @override
  ConsumerState<LinkPickerDialog> createState() => _LinkPickerDialogState();
}

class _LinkPickerDialogState extends ConsumerState<LinkPickerDialog> {
  NoteLinkType _type = NoteLinkType.task;
  String _search = '';

  bool _matches(String title) =>
      title.toLowerCase().contains(_search.trim().toLowerCase());

  @override
  Widget build(BuildContext context) {
    final List<({String id, String title, String? detail})> items;
    String empty;
    switch (_type) {
      case NoteLinkType.task:
        final tasks = ref.watch(allTasksProvider).value ?? const <TaskRecord>[];
        items = [
          for (final t in tasks)
            if (_matches(t.title))
              (
                id: t.id,
                title: t.title,
                detail: t.dueDate == null
                    ? null
                    : CalendarLayout.shortDay(t.dueDate!),
              ),
        ];
        empty = LinkPickerDialog.noTasks;
      case NoteLinkType.event:
        final events =
            ref.watch(allEventsProvider).value ?? const <EventRecord>[];
        items = [
          for (final e in events)
            if (e.seriesId == null && _matches(e.title))
              (
                id: e.id,
                title: e.title,
                detail: CalendarLayout.shortDay(e.startDate),
              ),
        ];
        empty = LinkPickerDialog.noEvents;
      case NoteLinkType.project:
      case NoteLinkType.recipe:
        items = const [];
        empty = LinkPickerDialog.later;
    }

    return AlertDialog(
      title: const Text(LinkPickerDialog.title),
      content: SizedBox(
        width: AppSizes.dialogMaxWidth,
        height: AppSizes.dialogMaxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final t in NoteLinkType.values)
                  ChoiceChip(
                    avatar: Icon(t.icon),
                    label: Text(t.label),
                    selected: t == _type,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_type.available)
              TextField(
                decoration: const InputDecoration(
                  hintText: LinkPickerDialog.searchHint,
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: items.isEmpty
                  ? Center(child: Text(empty, textAlign: TextAlign.center))
                  : ListView(
                      children: [
                        for (final item in items)
                          _LinkOption(
                            item: item,
                            linked: widget.existing.contains(
                              NoteLink(_type, item.id),
                            ),
                            onTap: () =>
                                Navigator.of(context)
                                    .pop(NoteLink(_type, item.id)),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _LinkOption extends StatelessWidget {
  const _LinkOption({
    required this.item,
    required this.linked,
    required this.onTap,
  });

  final ({String id, String title, String? detail}) item;
  final bool linked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: item.detail == null ? null : Text(item.detail!),
    trailing: linked ? const Icon(Icons.check) : null,
    enabled: !linked,
    onTap: onTap,
  );
}
