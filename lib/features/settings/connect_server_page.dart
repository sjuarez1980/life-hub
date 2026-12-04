import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// The hook for moving a device-only planner to a server. Step 0.6 (sync)
/// builds the real flow here: sign in, then upload this device's records
/// with the account's id as their owner.
class ConnectServerPage extends StatelessWidget {
  const ConnectServerPage({super.key});

  static const comingSoon =
      'Coming soon: connect this planner to your own server so it syncs to '
      'your other devices. Everything you have saved here will come with you.';

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Connect to a server',
      onBack: () => context.go(AuthRoutes.settings),
      children: const [
        EmptyState(icon: Icons.cloud_upload_outlined, message: comingSoon),
      ],
    );
  }
}
