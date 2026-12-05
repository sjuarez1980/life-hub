import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/features/capture/quick_add.dart';
import 'package:life_hub/features/notes/notes_page.dart';
import 'package:material_ui/material_ui.dart';

/// Global actions reachable from anywhere: quick add and search. Search is
/// a stub until that feature is built.
abstract final class QuickActions {
  static const String searchComingSoon = 'Search is coming soon.';

  /// Opens Quick Add (task, event, note, list item or reminder). On the
  /// Notes page it starts on Note. A saved note can be opened from there.
  static Future<void> openAdd(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final onNotes =
        router?.state.uri.path.startsWith(AppSection.notes.path) ?? false;
    return openQuickAdd(
      context,
      type: onNotes ? CaptureType.note : CaptureType.task,
      openNote: router == null ? null : (id) => router.go(NotesPage.pathOf(id)),
    );
  }

  static void openSearch(BuildContext context) => _show(context, searchComingSoon);

  static void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
