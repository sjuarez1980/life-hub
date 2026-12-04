import 'package:go_router/go_router.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/script_title.dart';
import 'package:material_ui/material_ui.dart';

/// Shown for a web address that matches no page.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ScriptTitle(
                'Page not found',
                level: ScriptTitleLevel.page,
                textAlign: TextAlign.center,
              ),
              EmptyState(
                icon: Icons.explore_off_outlined,
                message: "We couldn't find that page.",
                actionLabel: 'Go to Dashboard',
                onAction: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
