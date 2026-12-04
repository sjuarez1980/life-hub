import 'package:life_hub/app/placeholder_screen.dart';
import 'package:life_hub/app/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class LifeHubApp extends StatelessWidget {
  const LifeHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Life Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const PlaceholderScreen(),
    );
  }
}
