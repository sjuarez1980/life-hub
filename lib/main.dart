import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:life_hub/app/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  _registerFontLicenses();
  runApp(const LifeHubApp());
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
