import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/gallery/design_gallery_screen.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/shell/app_shell.dart';
import 'package:life_hub/app/shell/not_found_page.dart';
import 'package:life_hub/app/shell/section_page.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/features/auth/email_link_screens.dart';
import 'package:life_hub/features/auth/set_password_screen.dart';
import 'package:life_hub/features/auth/sign_in_screen.dart';
import 'package:life_hub/features/auth/welcome_screen.dart';
import 'package:life_hub/features/calendar/monthly/monthly_page.dart';
import 'package:life_hub/features/daily/daily_page.dart';
import 'package:life_hub/features/dashboard/dashboard_page.dart';
import 'package:life_hub/features/debug/calendar_debug_screen.dart';
import 'package:life_hub/features/debug/sync_probe_screen.dart';
import 'package:life_hub/features/debug/task_debug_screen.dart';
import 'package:life_hub/features/family/family_page.dart';
import 'package:life_hub/features/household/household_page.dart';
import 'package:life_hub/features/lists/lists_page.dart';
import 'package:life_hub/features/notes/notes_page.dart';
import 'package:life_hub/features/settings/account_page.dart';
import 'package:life_hub/features/settings/change_email_page.dart';
import 'package:life_hub/features/settings/change_password_page.dart';
import 'package:life_hub/features/settings/connect_server_page.dart';
import 'package:life_hub/features/settings/settings_page.dart';
import 'package:life_hub/features/weekly/weekly_page.dart';
import 'package:material_ui/material_ui.dart';

/// Debug-only route to the design gallery.
const String galleryPath = '/gallery';

/// Debug-only route to the Sync Probe screen.
const String syncProbePath = '/debug/sync-probe';

/// Debug-only route to the task data layer screen.
const String taskDebugPath = '/debug/tasks';

/// Debug-only route to the calendar data layer screen.
const String calendarDebugPath = '/debug/calendar';

/// Builds the app router: one shell branch per [AppSection], so each
/// section keeps its own navigation state when you switch away and back.
///
/// Every navigation passes through [AuthRoutes.redirect], and the router
/// re-checks whenever [auth] changes (sign in, sign out, session ended) or
/// [connecting] does (a device-only planner moving to a server stays on the
/// connect screen until [connectInProgress] is false).
GoRouter createAppRouter({
  required AuthController auth,
  required SideMenuController sideMenu,
  Listenable? connecting,
  bool Function() connectInProgress = _never,
  required bool enableKeyboardShortcuts,
  String initialLocation = '/',
}) {
  Page<void> page(Widget child) => NoTransitionPage(child: child);

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: connecting == null
        ? auth
        : Listenable.merge([auth, connecting]),
    redirect: (context, state) => AuthRoutes.redirect(
      auth.state,
      state.uri,
      connecting: connectInProgress(),
    ),
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      GoRoute(
        path: AuthRoutes.welcome,
        pageBuilder: (context, state) =>
            page(WelcomeScreen(from: state.uri.queryParameters['from'])),
      ),
      GoRoute(
        path: AuthRoutes.signIn,
        pageBuilder: (context, state) =>
            page(SignInScreen(from: state.uri.queryParameters['from'])),
      ),
      GoRoute(
        path: AuthRoutes.setPassword,
        pageBuilder: (context, state) => page(const SetPasswordScreen()),
      ),
      GoRoute(
        path: '${AuthRoutes.resetPassword}/:token',
        pageBuilder: (context, state) =>
            page(ResetPasswordScreen(token: state.pathParameters['token']!)),
      ),
      GoRoute(
        path: '${AuthRoutes.confirmEmail}/:token',
        pageBuilder: (context, state) =>
            page(ConfirmEmailScreen(token: state.pathParameters['token']!)),
      ),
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
                if (section == AppSection.settings)
                  GoRoute(
                    path: section.path,
                    name: section.name,
                    pageBuilder: (context, state) =>
                        page(const SettingsPage()),
                    routes: [
                      GoRoute(
                        path: 'account',
                        pageBuilder: (context, state) =>
                            page(const AccountPage()),
                        routes: [
                          GoRoute(
                            path: 'password',
                            pageBuilder: (context, state) =>
                                page(const ChangePasswordPage()),
                          ),
                          GoRoute(
                            path: 'email',
                            pageBuilder: (context, state) =>
                                page(const ChangeEmailPage()),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'connect',
                        pageBuilder: (context, state) =>
                            page(const ConnectServerPage()),
                      ),
                    ],
                  )
                else if (section == AppSection.notes)
                  GoRoute(
                    path: section.path,
                    name: section.name,
                    pageBuilder: (context, state) => page(const NotesPage()),
                    routes: [
                      GoRoute(
                        path: ':id',
                        pageBuilder: (context, state) => page(
                          NotesPage(noteId: state.pathParameters['id']),
                        ),
                      ),
                    ],
                  )
                else if (section == AppSection.family)
                  GoRoute(
                    path: section.path,
                    name: section.name,
                    pageBuilder: (context, state) => page(const FamilyPage()),
                    routes: [
                      // Before ":id", so it isn't read as a profile.
                      GoRoute(
                        path: 'calendar',
                        pageBuilder: (context, state) =>
                            page(const FamilyPage(calendar: true)),
                      ),
                      GoRoute(
                        path: ':id',
                        pageBuilder: (context, state) => page(
                          FamilyPage(memberId: state.pathParameters['id']),
                        ),
                      ),
                    ],
                  )
                else if (section == AppSection.household)
                  GoRoute(
                    path: section.path,
                    name: section.name,
                    pageBuilder: (context, state) => page(const HouseholdPage()),
                    routes: [
                      GoRoute(
                        path: 'projects',
                        pageBuilder: (context, state) =>
                            page(const HouseholdPage(tab: HouseholdTab.projects)),
                        routes: [
                          GoRoute(
                            path: ':id',
                            pageBuilder: (context, state) => page(
                              HouseholdPage(
                                tab: HouseholdTab.projects,
                                projectId: state.pathParameters['id'],
                              ),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'maintenance',
                        pageBuilder: (context, state) =>
                            page(const HouseholdPage(tab: HouseholdTab.maintenance)),
                        routes: [
                          GoRoute(
                            path: ':id',
                            pageBuilder: (context, state) => page(
                              HouseholdPage(
                                tab: HouseholdTab.maintenance,
                                itemId: state.pathParameters['id'],
                              ),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'routines',
                        pageBuilder: (context, state) =>
                            page(const HouseholdPage(tab: HouseholdTab.routines)),
                      ),
                      GoRoute(
                        path: 'inventory',
                        pageBuilder: (context, state) =>
                            page(const HouseholdPage(tab: HouseholdTab.inventory)),
                      ),
                    ],
                  )
                else if (section == AppSection.lists)
                  GoRoute(
                    path: section.path,
                    name: section.name,
                    pageBuilder: (context, state) => page(const ListsPage()),
                    routes: [
                      GoRoute(
                        path: ':id',
                        pageBuilder: (context, state) => page(
                          ListsPage(listId: state.pathParameters['id']),
                        ),
                      ),
                    ],
                  )
                else
                  GoRoute(
                    path: section.path,
                    name: section.name,
                    pageBuilder: (context, state) => page(
                      switch (section) {
                        AppSection.dashboard => const DashboardPage(),
                        AppSection.monthly => const MonthlyPage(),
                        AppSection.weekly => const WeeklyPage(),
                        AppSection.daily => const DailyPage(),
                        _ => SectionPage(section: section),
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
      if (kDebugMode) ...[
        GoRoute(
          path: galleryPath,
          builder: (context, state) => const DesignGalleryScreen(),
        ),
        GoRoute(
          path: syncProbePath,
          builder: (context, state) => const SyncProbeScreen(),
        ),
        GoRoute(
          path: taskDebugPath,
          builder: (context, state) => const TaskDebugScreen(),
        ),
        GoRoute(
          path: calendarDebugPath,
          builder: (context, state) => const CalendarDebugScreen(),
        ),
      ],
    ],
  );
}

bool _never() => false;
