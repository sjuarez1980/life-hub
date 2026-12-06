import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// The details chips for one person's Family Hub row: which of
/// [DashboardField] show besides the name. Saved as each one is tapped.
class DashboardFieldChips extends ConsumerWidget {
  const DashboardFieldChips({required this.member, super.key});

  final FamilyMemberRecord member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = member.dashboardFields ?? DashboardField.defaults;
    final repo = ref.read(familyRepositoryProvider);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final field in DashboardField.values)
          FilterChip(
            label: Text(field.label),
            selected: shown.contains(field),
            onSelected: (on) => unawaited(
              repo.setDashboardFields(member.id, {
                for (final f in shown)
                  if (f != field) f,
                if (on) field,
              }),
            ),
          ),
      ],
    );
  }
}

/// Customize's Family Hub section: a switch per person for whether they
/// show on the card, and for each one shown, the details to show.
class FamilyHubSettings extends ConsumerWidget {
  const FamilyHubSettings({super.key});

  static const title = 'Family Hub card';
  static const help =
      'Choose who shows and what. The name always shows; contacts, notes '
      'and school details never do.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(familyMembersProvider).value ?? const <FamilyMemberRecord>[];
    if (members.isEmpty) return const SizedBox.shrink();
    final layout = ref.watch(plannerSettingsProvider).value?.dashboardLayout;
    final settings = ref.read(userSettingsRepositoryProvider);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: textTheme.titleSmall),
        Text(help, style: textTheme.bodySmall),
        for (final m in members) ...[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: MemberAvatar.of(m, size: AppSizes.iconLg),
            title: Text(m.name),
            value: layout?.showsMember(m.id) ?? true,
            onChanged: (on) =>
                unawaited(settings.updateDashboardLayout((l) => l.withMemberShown(m.id, on))),
          ),
          if (layout?.showsMember(m.id) ?? true)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: DashboardFieldChips(member: m),
            ),
        ],
      ],
    );
  }
}
