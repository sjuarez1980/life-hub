import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Opens an editor the way the window size suits: on compact screens a
/// bottom sheet (full height when [fullHeight], otherwise as tall as its
/// content), on medium and expanded screens a centered dialog.
///
/// Tapping outside or pressing back asks the editor first (see
/// [EditorFrame]), so unsaved changes aren't lost by accident.
Future<T?> showAdaptiveEditor<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool fullHeight = true,
}) {
  final size = Breakpoints.of(MediaQuery.sizeOf(context).width);
  if (size == WindowSize.compact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Dragging down would close it without asking about unsaved changes.
      enableDrag: false,
      builder: (context) {
        final child = Padding(
          // Keep fields above the on-screen keyboard.
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: builder(context),
        );
        return fullHeight ? SizedBox.expand(child: child) : child;
      },
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: AppSizes.dialogMinWidth,
          maxWidth: AppSizes.dialogMaxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: builder(context),
      ),
    ),
  );
}

/// Asks whether to throw away unsaved changes. True means discard.
Future<bool> confirmDiscard(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(EditorFrame.discardTitle),
        content: const Text('Your changes will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(EditorFrame.keepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(EditorFrame.discard),
          ),
        ],
      ),
    ) ??
    false;

/// Asks before deleting something. True means delete.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(EditorFrame.deleteLabel),
          ),
        ],
      ),
    ) ??
    false;

/// The common frame of an editor: a title row with Close, Delete (when
/// [onDelete] is given) and Save, then the fields, scrolling when they
/// don't fit.
///
/// While [dirty], leaving without saving (Close, back, tapping outside)
/// asks first.
class EditorFrame extends StatelessWidget {
  const EditorFrame({
    required this.title,
    required this.children,
    required this.onSave,
    this.onDelete,
    this.dirty = false,
    this.saving = false,
    this.saveLabel = 'Save',
    this.scroll = true,
    super.key,
  });

  static const discardTitle = 'Discard changes?';
  static const keepEditing = 'Keep editing';
  static const discard = 'Discard';
  static const deleteLabel = 'Delete';

  final String title;
  final List<Widget> children;
  final VoidCallback? onSave;

  /// Deletes what is being edited; null hides the Delete button (new items).
  final VoidCallback? onDelete;
  final bool dirty;
  final bool saving;
  final String saveLabel;

  /// Whether the fields scroll (false for short forms sized to content).
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
    return PopScope<Object?>(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await confirmDiscard(context)) navigator.pop();
      },
      child: Material(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Close',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: deleteLabel,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: saving ? null : onDelete,
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilledButton(
                      onPressed: saving ? null : onSave,
                      child: Text(saveLabel),
                    ),
                  ),
                ],
              ),
            ),
            if (scroll)
              Flexible(child: SingleChildScrollView(child: body))
            else
              body,
          ],
        ),
      ),
    );
  }
}
