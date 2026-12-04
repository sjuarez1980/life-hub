import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/features/auth/auth_layout.dart';
import 'package:material_ui/material_ui.dart';

/// First launch: choose how to use the app.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.from});

  /// Where to go after signing in (a page typed into the address bar).
  final String? from;

  static const signInLabel = 'Sign in to my server';
  static const deviceOnlyLabel = 'Use on this device only';
  static const webNote =
      'On the web, your planner is always kept on your server: a browser can '
      'lose its saved data when site data is cleared.';

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final planner = PlannerColors.of(context);
    final allowsDeviceOnly = auth.environment.allowsDeviceOnly;

    return AuthLayout(
      title: 'Welcome',
      children: [
        Text(
          'Your days, home and family plans, all in one place. '
          'How would you like to use The Life Hub?',
          style: textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        _ChoiceCard(
          icon: Icons.cloud_outlined,
          title: signInLabel,
          body: 'Your planner syncs across your phone, tablet and the web.',
          onTap: () => context.go(AuthRoutes.signInPath(from: from)),
        ),
        if (allowsDeviceOnly) ...[
          const SizedBox(height: AppSpacing.md),
          _ChoiceCard(
            icon: Icons.phone_android_outlined,
            title: deviceOnlyLabel,
            body:
                'No account needed, and nothing leaves this phone. '
                'You can connect to a server later.',
            onTap: auth.chooseDeviceOnly,
          ),
        ] else ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            webNote,
            style: textTheme.bodyMedium?.copyWith(color: planner.mutedText),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final planner = PlannerColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadii.card);

    return Semantics(
      button: true,
      child: Material(
        color: planner.blush,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(icon, color: planner.onHighlight, size: AppSizes.iconLg),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          color: planner.onHighlight,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        body,
                        style: textTheme.bodyMedium?.copyWith(
                          color: planner.onHighlight,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
