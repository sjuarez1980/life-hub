import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/shell/quick_actions.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder page for a section: its header and a friendly empty state.
/// Each feature replaces this with its real page as it is built.
class SectionPage extends StatelessWidget {
  const SectionPage({super.key, required this.section});

  final AppSection section;

  @override
  Widget build(BuildContext context) {
    final action = section.emptyAction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(section: section),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.readableWidth,
                ),
                child: Column(
                  children: [
                    EmptyState(
                      icon: section.icon,
                      message: section.emptyMessage,
                      actionLabel: action,
                      onAction: action == null
                          ? null
                          : () => QuickActions.openAdd(context),
                    ),
                    if (kDebugMode && section == AppSection.settings)
                      OutlinedButton.icon(
                        onPressed: () => context.push(galleryPath),
                        icon: const Icon(Icons.palette_outlined),
                        label: const Text('Design gallery (debug)'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
