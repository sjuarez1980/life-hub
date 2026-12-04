import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry, kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:life_hub/app/app.dart';
import 'package:life_hub/app/planner_setups.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_prefs.dart';
import 'package:life_hub/core/auth/local_network.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/auth/session_storage.dart';
import 'package:life_hub/core/database/open_database.dart';
import 'package:life_hub/core/sync/network_signal.dart';
import 'package:life_hub/core/sync/sync_controller.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Web addresses look like /weekly instead of /#/weekly. No effect on
  // Android.
  usePathUrlStrategy();
  _registerFontLicenses();

  final sideMenuStore = await SharedPrefsSideMenuStore.create();
  final database = openAppDatabase();
  final auth = AuthController(
    prefs: await SharedPrefsAuthPrefs.create(),
    // Android keeps the session in the Keystore; the web in localStorage,
    // as PocketBase's own web client does.
    sessions: kIsWeb
        ? await BrowserSessionStorage.create()
        : SecureSessionStorage(),
    environment: AppEnvironment.current,
    // Android 17+ asks before the app may reach a server on the local
    // network; nothing to ask on the web.
    localNetwork: kIsWeb
        ? const NoLocalNetworkCheck()
        : AndroidLocalNetworkPermission(),
    localData: database,
  );
  await auth.init();
  // Picks the sync backend from the sign-in state and keeps it running.
  final sync = SyncController(
    db: database,
    auth: auth,
    network: ConnectivityNetworkSignal(),
    // Default categories for a new planner, and the like.
    setups: plannerSetups,
  );
  // Resumes a move to a server that was interrupted last time.
  await sync.connect.init();

  runApp(LifeHubApp(auth: auth, sync: sync, sideMenuStore: sideMenuStore));
}

/// Bundled fonts are under the SIL Open Font License, which asks that the
/// license travel with the font. This adds them to the app's license page.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (font, file) in [
      ('Great Vibes', 'assets/fonts/GreatVibes-OFL.txt'),
      ('Nunito', 'assets/fonts/Nunito-OFL.txt'),
    ]) {
      final text = await rootBundle.loadString(file);
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
}
