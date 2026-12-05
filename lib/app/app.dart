import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/app/routing/app_router.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:life_hub/app/sync_scope.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/sync/sync_controller.dart';
import 'package:material_ui/material_ui.dart';

class LifeHubApp extends StatefulWidget {
  const LifeHubApp({
    super.key,
    required this.auth,
    required this.sync,
    required this.sideMenuStore,
    this.initialLocation = '/',
    this.enableKeyboardShortcuts = kIsWeb,
    this.overrides = const [],
  });

  /// Sign-in state; call [AuthController.init] before showing the app.
  final AuthController auth;

  /// Local database, writer and sync for whoever is signed in.
  final SyncController sync;

  /// Where the side-menu collapsed/expanded choice is saved.
  final SideMenuStore sideMenuStore;

  /// First page to show. On the web the browser address wins.
  final String initialLocation;

  /// Ctrl+K / N shortcuts. On by default on the web only.
  final bool enableKeyboardShortcuts;

  /// Extra provider overrides (tests replace things like the file picker).
  final List<Override> overrides;

  @override
  State<LifeHubApp> createState() => _LifeHubAppState();
}

class _LifeHubAppState extends State<LifeHubApp> {
  late final SideMenuController _sideMenu = SideMenuController(
    widget.sideMenuStore,
  );

  // Created once; rebuilding the router would reset navigation.
  late final GoRouter _router = createAppRouter(
    auth: widget.auth,
    sideMenu: _sideMenu,
    connecting: widget.sync.connect,
    connectInProgress: () => widget.sync.connect.inProgress,
    enableKeyboardShortcuts: widget.enableKeyboardShortcuts,
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    _sideMenu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        syncControllerProvider.overrideWithValue(widget.sync),
        ...widget.overrides,
      ],
      child: MaterialApp.router(
        title: 'The Life Hub',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        routerConfig: _router,
        builder: (context, child) => AppScope(
          auth: widget.auth,
          child: SyncScope(
            sync: widget.sync,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
