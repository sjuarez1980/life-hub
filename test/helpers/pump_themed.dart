import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps [child] inside the app theme (light or dark) on a Scaffold.
Future<void> pumpThemed(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  double textScale = 1,
}) {
  return tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Scaffold(
          body: Center(
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    ),
  );
}
