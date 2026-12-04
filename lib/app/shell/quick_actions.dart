import 'package:life_hub/features/capture/quick_add.dart';
import 'package:material_ui/material_ui.dart';

/// Global actions reachable from anywhere: quick add and search. Search is
/// a stub until that feature is built.
abstract final class QuickActions {
  static const String searchComingSoon = 'Search is coming soon.';

  /// Opens Quick Add (task, event, note, list item or reminder).
  static Future<void> openAdd(BuildContext context) => openQuickAdd(context);

  static void openSearch(BuildContext context) => _show(context, searchComingSoon);

  static void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
