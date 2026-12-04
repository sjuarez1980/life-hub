import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/features/auth/sign_out_flow.dart';
import 'package:material_ui/material_ui.dart';

/// Settings > Account: who is signed in, password, email, sign out.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final state = auth.state;
    if (state is! SignedIn) return const SizedBox.shrink();
    final account = state.account;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SubPage(
      title: 'Account',
      onBack: () => context.go(AuthRoutes.settings),
      children: [
        PlannerCard(
          title: account.displayName,
          icon: Icons.person_outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(account.email, style: textTheme.bodyMedium),
              Text(
                'Server: ${ServerAddress.display(account.serverUrl)}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Change password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(AuthRoutes.changePassword),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.alternate_email),
                title: const Text('Change email'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(AuthRoutes.changeEmail),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: scheme.error,
            minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
          ),
          onPressed: () => signOutWithWarning(context, auth),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}
