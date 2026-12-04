import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/gallery/design_gallery_screen.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/app_shell.dart';
import 'package:life_hub/app/shell/not_found_page.dart';
import 'package:life_hub/app/shell/section_page.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';

/// Debug-only route to the design gallery.
const String galleryPath = '/gallery';

/// Builds the app router: one shell branch per [AppSection], so each
/// section keeps its own navigation state when you switch away and back.
GoRouter createAppRouter({
  required SideMenuController sideMenu,
  required bool enableKeyboardShortcuts,
  String initialLocation = '/',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(
          navigationShell: navigationShell,
          sideMenu: sideMenu,
          enableKeyboardShortcuts: enableKeyboardShortcuts,
        ),
        branches: [
          for (final section in AppSection.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: section.path,
                  name: section.name,
                  pageBuilder: (context, state) =>
                      NoTransitionPage(child: SectionPage(section: section)),
                ),
              ],
            ),
        ],
      ),
      if (kDebugMode)
        GoRoute(
          path: galleryPath,
          builder: (context, state) => const DesignGalleryScreen(),
        ),
    ],
  );
}
