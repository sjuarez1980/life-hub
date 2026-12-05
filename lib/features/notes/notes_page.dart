import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/notes/note_editor.dart';
import 'package:life_hub/features/notes/notes_list.dart';
import 'package:material_ui/material_ui.dart';

/// The Notes page. Expanded windows show the list and the open note side
/// by side; compact and medium windows show the list, and a note opens as
/// its own screen (`/notes/<id>`, so the back button returns to the list).
class NotesPage extends ConsumerWidget {
  const NotesPage({this.noteId, super.key});

  static const pickOne = 'Pick a note to read or edit it.';

  /// The route of one note.
  static String pathOf(String id) => '${AppSection.notes.path}/$id';

  /// The note open, from the route.
  final String? noteId;

  /// Whether the list and the open note sit side by side at [windowWidth].
  static bool sideBySide(double windowWidth) =>
      Breakpoints.of(windowWidth) == WindowSize.expanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = Breakpoints.of(width) == WindowSize.compact;
    final pad = compact ? AppSpacing.md : AppSpacing.lg;
    final id = noteId;

    void open(String id) => context.go(pathOf(id));
    void backToList() => context.go(AppSection.notes.path);
    Future<void> newNote() async {
      final created = await ref.read(noteRepositoryProvider).create();
      if (context.mounted) open(created);
    }

    final list = NotesList(
      selectedId: id,
      onOpen: open,
      onNew: () => unawaited(newNote()),
    );

    if (!sideBySide(width)) {
      if (id != null) {
        return Padding(
          padding: EdgeInsets.fromLTRB(pad, AppSpacing.sm, pad, 0),
          child: _Readable(
            child: NoteEditor(
              key: ValueKey(id),
              noteId: id,
              onBack: backToList,
              onDeleted: backToList,
            ),
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(section: AppSection.notes),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: list,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(section: AppSection.notes),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: pad),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: AppSizes.notesListWidth, child: list),
                const VerticalDivider(width: AppSpacing.xl),
                Expanded(
                  child: id == null
                      ? const Center(
                          child: EmptyState(
                            icon: Icons.sticky_note_2_outlined,
                            message: pickOne,
                          ),
                        )
                      : _Readable(
                          child: NoteEditor(
                            key: ValueKey(id),
                            noteId: id,
                            onDeleted: backToList,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Keeps the editor's lines a readable length on wide windows.
class _Readable extends StatelessWidget {
  const _Readable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.noteEditorMaxWidth),
      child: child,
    ),
  );
}
