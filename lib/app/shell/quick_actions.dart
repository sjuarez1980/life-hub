import 'package:material_ui/material_ui.dart';

/// Global actions reachable from anywhere: quick add and search.
/// Both are stubs until those features are built.
abstract final class QuickActions {
  static const String addComingSoon = 'Quick add is coming soon.';
  static const String searchComingSoon = 'Search is coming soon.';

  static void openAdd(BuildContext context) => _show(context, addComingSoon);

  static void openSearch(BuildContext context) =>
      _show(context, searchComingSoon);

  static void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
