import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/notes/domain/markdown_edit.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The notes list: search, order, the archive, and the notes (pinned
/// first). Tapping a note calls [onOpen].
class NotesList extends ConsumerStatefulWidget {
  const NotesList({
    required this.onOpen,
    required this.onNew,
    this.selectedId,
    super.key,
  });

  static const searchHint = 'Search notes';
  static const clearSearch = 'Clear search';
  static const sortTooltip = 'Sort notes';
  static const archivedLabel = 'Archived';
  static const newNote = 'New note';
  static const noNotes = 'No notes yet. Write down anything you want to keep.';
  static const noArchived = 'No archived notes.';
  static const pinnedLabel = 'Pinned';

  /// Below this list width the filter row has no room for button labels.
  static const _roomyWidth = 440.0;

  /// "No notes match "plumber"."
  static String noMatch(String search) => 'No notes match "${search.trim()}".';

  /// "Today", "Yesterday", "Fri, Dec 4" (with the year when not this year).
  static String updatedLabel(DateTime updated, LocalDate today) {
    final day = LocalDate.fromDateTime(updated.toLocal());
    if (day == today) return 'Today';
    if (day == today.addDays(-1)) return 'Yesterday';
    final short = CalendarLayout.shortDay(day);
    return day.year == today.year ? short : '$short, ${day.year}';
  }

  final ValueChanged<String> onOpen;
  final VoidCallback onNew;

  /// The note open beside the list (expanded layout).
  final String? selectedId;

  @override
  ConsumerState<NotesList> createState() => _NotesListState();
}

class _NotesListState extends ConsumerState<NotesList> {
  late final _search = TextEditingController(
    text: ref.read(notesViewProvider).search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(notesViewProvider);
    final controller = ref.read(notesViewProvider.notifier);
    final notes = ref.watch(notesListProvider);
    final today = ref.watch(todayProvider);
    final colors = ref.watch(categoryColorsProvider);
    final planner = PlannerColors.of(context);
    final theme = Theme.of(context);

    final list = notes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Notes could not load: $e')),
      data: (rows) {
        if (rows.isEmpty) {
          final searching = view.search.trim().isNotEmpty;
          return SingleChildScrollView(
            child: EmptyState(
              icon: searching ? Icons.search_off : Icons.sticky_note_2_outlined,
              message: searching
                  ? NotesList.noMatch(view.search)
                  : view.archived
                  ? NotesList.noArchived
                  : NotesList.noNotes,
              actionLabel: searching || view.archived
                  ? null
                  : NotesList.newNote,
              onAction: searching || view.archived ? null : widget.onNew,
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final note = rows[i];
            final snippet = MarkdownEdit.snippet(note.content);
            final category = colors[note.category];
            return ListTile(
              key: ValueKey('note-${note.id}'),
              selected: note.id == widget.selectedId,
              selectedTileColor: planner.blush,
              onTap: () => widget.onOpen(note.id),
              title: Row(
                children: [
                  if (note.pinned)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: Icon(
                        Icons.push_pin,
                        size: AppSizes.iconSm,
                        color: theme.colorScheme.primary,
                        semanticLabel: NotesList.pinnedLabel,
                      ),
                    ),
                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              subtitle: snippet.isEmpty
                  ? null
                  : Text(snippet, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    NotesList.updatedLabel(note.clientUpdated, today),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: planner.mutedText,
                    ),
                  ),
                  if (category != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    CategoryDot(category),
                  ],
                ],
              ),
            );
          },
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: NotesList.searchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: view.search.isEmpty
                ? null
                : IconButton(
                    tooltip: NotesList.clearSearch,
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      controller.search('');
                    },
                  ),
          ),
          onChanged: controller.search,
        ),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < NotesList._roomyWidth;
            return Row(
              children: [
                FilterChip(
                  avatar: const Icon(Icons.inventory_2_outlined),
                  label: const Text(NotesList.archivedLabel),
                  selected: view.archived,
                  onSelected: controller.showArchived,
                ),
                const SizedBox(width: AppSpacing.sm),
                PopupMenuButton<NoteSort>(
                  tooltip: NotesList.sortTooltip,
                  initialValue: view.sort,
                  onSelected: controller.sortBy,
                  itemBuilder: (_) => [
                    for (final s in NoteSort.values)
                      CheckedPopupMenuItem(
                        value: s,
                        checked: s == view.sort,
                        child: Text(s.label),
                      ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sort, size: AppSizes.iconSm),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          view.sort.label,
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                if (narrow)
                  // No room for the label: it stays as the tooltip.
                  IconButton(
                    tooltip: NotesList.newNote,
                    onPressed: widget.onNew,
                    icon: const Icon(Icons.add),
                  )
                else
                  TextButton.icon(
                    onPressed: widget.onNew,
                    icon: const Icon(Icons.add),
                    label: const Text(NotesList.newNote),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(child: list),
      ],
    );
  }
}

/// A file size people can read: "2.4 MB".
String formatBytes(int? bytes) {
  if (bytes == null) return '';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
