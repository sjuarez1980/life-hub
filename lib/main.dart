import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:life_hub/app/app.dart';
import 'package:life_hub/app/shell/side_menu_controller.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Web addresses look like /weekly instead of /#/weekly. No effect on
  // Android.
  usePathUrlStrategy();
  _registerFontLicenses();
  final sideMenuStore = await SharedPrefsSideMenuStore.create();
  runApp(LifeHubApp(sideMenuStore: sideMenuStore));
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
