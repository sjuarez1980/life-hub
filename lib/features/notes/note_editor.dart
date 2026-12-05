import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/utils/autosaver.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/notes/domain/markdown_edit.dart';
import 'package:life_hub/features/notes/note_attachments_view.dart';
import 'package:life_hub/features/notes/note_links_view.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:material_ui/material_ui.dart';

/// What the editor holds for autosaving.
typedef NoteText = ({String title, String content});

/// Edits one note. Typing saves on its own shortly after it pauses (and
/// when the editor closes), to this device first, so it works offline.
class NoteEditor extends ConsumerStatefulWidget {
  const NoteEditor({
    required this.noteId,
    this.onBack,
    this.onDeleted,
    super.key,
  });

  static const titleHint = 'Title';
  static const contentHint = 'Write your note…';
  static const saving = 'Saving…';
  static const saved = 'Saved';
  static const back = 'Back to notes';
  static const pin = 'Pin';
  static const unpin = 'Unpin';
  static const archive = 'Archive';
  static const unarchive = 'Move out of the archive';
  static const delete = 'Delete note';
  static const deleteTitle = 'Delete this note?';
  static const deleteMessage = 'The note and its attachments will be deleted.';
  static const gone = 'This note was deleted.';
  static const details = 'Category and tags';
  static const archivedNotice = 'This note is archived.';

  /// Toolbar buttons: tooltip and what each one does.
  static const bold = 'Bold';
  static const italic = 'Italic';
  static const heading = 'Heading';
  static const bullets = 'Bulleted list';
  static const checklist = 'Checklist';

  final String noteId;

  /// Shows a back button (compact and medium, where the editor is its own
  /// screen).
  final VoidCallback? onBack;

  /// Called after the note is deleted here.
  final VoidCallback? onDeleted;

  @override
  ConsumerState<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends ConsumerState<NoteEditor> {
  // Read up front: the last save runs while the editor closes, when ref
  // can no longer be used.
  late final NoteRepository _repo;
  late final Autosaver<NoteText> _autosaver = Autosaver(save: _save);
  final _title = TextEditingController();
  final _content = TextEditingController();
  final _titleFocus = FocusNode();
  final _contentFocus = FocusNode();
  bool _loaded = false;

  /// Text is being put in from the database, not typed.
  bool _applying = false;

  /// The text last saved or shown from the database.
  NoteText _shown = (title: '', content: '');

  @override
  void initState() {
    super.initState();
    _repo = ref.read(noteRepositoryProvider);
    _title.addListener(_changed);
    _content.addListener(_changed);
  }

  @override
  void dispose() {
    // Anything typed in the last moment is saved on the way out.
    unawaited(_autosaver.dispose());
    _title.dispose();
    _content.dispose();
    _titleFocus.dispose();
    _contentFocus.dispose();
    super.dispose();
  }

  NoteText get _current => (title: _title.text, content: _content.text);

  void _changed() {
    if (!_loaded || _applying || _current == _shown) return;
    _autosaver.changed(_current);
    setState(() {});
  }

  Future<void> _save(NoteText text) async {
    _shown = text;
    await _repo.saveText(
      widget.noteId,
      title: text.title,
      content: text.content,
    );
    if (mounted) setState(() {});
  }

  /// Shows the note's text from the database: once at the start, and
  /// later when another device changed it and nothing is being typed.
  void _show(NoteRecord note) {
    final title = note.title == NoteRepository.untitled ? '' : note.title;
    final text = (title: title, content: note.content ?? '');
    if (_loaded) {
      final typing =
          _autosaver.pending || _titleFocus.hasFocus || _contentFocus.hasFocus;
      if (typing || text == _shown) return;
    }
    _shown = text;
    _applying = true;
    _title.text = text.title;
    _content.text = text.content;
    _applying = false;
    _loaded = true;
  }

  void _format(TextEditingValue Function(TextEditingValue v) change) {
    _content.value = change(_content.value);
    _contentFocus.requestFocus();
  }

  Future<void> _delete() async {
    final yes =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(NoteEditor.deleteTitle),
            content: const Text(NoteEditor.deleteMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
    if (!yes) return;
    _loaded = false; // nothing more to save
    await _repo.delete(widget.noteId);
    widget.onDeleted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final note = ref.watch(noteProvider(widget.noteId));
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final row = note.value;
    if (row == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.onBack != null) _BackButton(onBack: widget.onBack!),
          Expanded(
            child: Center(
              child: note.isLoading
                  ? const CircularProgressIndicator()
                  : const Text(NoteEditor.gone),
            ),
          ),
        ],
      );
    }
    _show(row);

    Widget tool(
      String tooltip,
      IconData icon,
      TextEditingValue Function(TextEditingValue) f,
    ) => IconButton(
      tooltip: tooltip,
      icon: Icon(icon),
      onPressed: () => _format(f),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        Row(
          children: [
            if (widget.onBack != null) _BackButton(onBack: widget.onBack!),
            Text(
              _autosaver.pending ? NoteEditor.saving : NoteEditor.saved,
              style: theme.textTheme.labelMedium?.copyWith(
                color: planner.mutedText,
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: row.pinned ? NoteEditor.unpin : NoteEditor.pin,
              isSelected: row.pinned,
              icon: const Icon(Icons.push_pin_outlined),
              selectedIcon: const Icon(Icons.push_pin),
              onPressed: () => _repo.setPinned(row.id, !row.pinned),
            ),
            IconButton(
              tooltip: row.archived ? NoteEditor.unarchive : NoteEditor.archive,
              icon: Icon(
                row.archived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
              ),
              onPressed: () => _repo.setArchived(row.id, !row.archived),
            ),
            IconButton(
              tooltip: NoteEditor.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          ],
        ),
        if (row.archived)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              NoteEditor.archivedNotice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: planner.mutedText,
              ),
            ),
          ),
        TextField(
          controller: _title,
          focusNode: _titleFocus,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          style: theme.textTheme.titleLarge,
          decoration: const InputDecoration(
            hintText: NoteEditor.titleHint,
            counterText: '',
            border: InputBorder.none,
          ),
          onSubmitted: (_) => _contentFocus.requestFocus(),
        ),
        Wrap(
          children: [
            tool(
              NoteEditor.bold,
              Icons.format_bold,
              (v) => MarkdownEdit.toggleWrap(v, '**'),
            ),
            tool(
              NoteEditor.italic,
              Icons.format_italic,
              (v) => MarkdownEdit.toggleWrap(v, '_'),
            ),
            tool(
              NoteEditor.heading,
              Icons.title,
              (v) => MarkdownEdit.toggleLinePrefix(v, '# '),
            ),
            tool(
              NoteEditor.bullets,
              Icons.format_list_bulleted,
              (v) => MarkdownEdit.toggleLinePrefix(v, '- '),
            ),
            tool(
              NoteEditor.checklist,
              Icons.checklist,
              (v) => MarkdownEdit.toggleLinePrefix(v, '- [ ] '),
            ),
          ],
        ),
        const Divider(height: 1),
        TextField(
          controller: _content,
          focusNode: _contentFocus,
          minLines: 8,
          maxLines: null,
          maxLength: 100000,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: NoteEditor.contentHint,
            counterText: '',
            border: InputBorder.none,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        NoteLinksView(note: row),
        const SizedBox(height: AppSpacing.md),
        NoteAttachmentsView(noteId: row.id),
        const SizedBox(height: AppSpacing.sm),
        ExpansionTile(
          title: const Text(NoteEditor.details),
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: AppSpacing.md),
          children: [
            CategoryPicker(
              value: row.category,
              onChanged: (c) => _repo.setCategory(row.id, c),
            ),
            TagPicker(
              value: row.tags,
              onChanged: (t) => _repo.setTags(row.id, t),
            ),
          ],
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: NoteEditor.back,
    icon: const Icon(Icons.arrow_back),
    onPressed: onBack,
  );
}
