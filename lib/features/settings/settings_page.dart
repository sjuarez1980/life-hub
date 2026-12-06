import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/routing/app_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/features/settings/calendar_settings_card.dart';
import 'package:life_hub/features/settings/settings_sections.dart';
import 'package:material_ui/material_ui.dart';

/// Settings: the account (server mode) or the device-only storage note,
/// then Profile, Appearance, Calendar, Notifications, Data and privacy,
/// and About.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const deviceOnlyNote =
      'Your planner is stored only on this phone. If the phone is lost or '
      "reset, your data is gone unless you've exported a backup.";
  static const connectLabel = 'Connect to a server later';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(section: AppSection.settings),
        Expanded(
          child: ReadableColumn(
            children: [
              switch (state) {
                SignedIn(:final account) => PlannerCard(
                  title: 'Account',
                  icon: Icons.person_outline,
                  action: PlannerCardAction(
                    label: 'Manage',
                    onPressed: () => context.go(AuthRoutes.account),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(account.displayName, style: textTheme.titleMedium),
                      Text(account.email, style: textTheme.bodyMedium),
                      Text(
                        'Synced with ${ServerAddress.display(account.serverUrl)}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                DeviceOnly() => PlannerCard(
                  title: 'This device only',
                  icon: Icons.phone_android_outlined,
                  tone: PlannerCardTone.blush,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(deviceOnlyNote, style: textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.md),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilledButton.tonalIcon(
                          onPressed: () => context.go(AuthRoutes.connectServer),
                          icon: const Icon(Icons.cloud_upload_outlined),
                          label: const Text(connectLabel),
                        ),
                      ),
                    ],
                  ),
                ),
                _ => const SizedBox.shrink(),
              },
              if (state is SignedIn || state is DeviceOnly)
                for (final card in const [
                  ProfileCard(),
                  AppearanceCard(),
                  CalendarSettingsCard(),
                  NotificationsCard(),
                  OptionalSectionsCard(),
                  DataPrivacyCard(),
                  AboutCard(),
                ]) ...[const SizedBox(height: AppSpacing.lg), card],
              if (kDebugMode) ...[
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.push(galleryPath),
                      icon: const Icon(Icons.palette_outlined),
                      label: const Text('Design gallery (debug)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push(syncProbePath),
                      icon: const Icon(Icons.sync_alt),
                      label: const Text('Sync probe (debug)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push(taskDebugPath),
                      icon: const Icon(Icons.checklist),
                      label: const Text('Tasks (debug)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push(calendarDebugPath),
                      icon: const Icon(Icons.calendar_month),
                      label: const Text('Calendar (debug)'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
