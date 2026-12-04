import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:life_hub/app/gallery/design_gallery_screen.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:material_ui/material_ui.dart';

/// Temporary first screen until the real shell and dashboard exist.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ScriptTitle(
                'The Life Hub',
                level: ScriptTitleLevel.page,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Plan it. Do it. Love this life.',
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (kDebugMode) ...[
                const SizedBox(height: AppSpacing.xl),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DesignGalleryScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.palette_outlined),
                  label: const Text('Design gallery'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
