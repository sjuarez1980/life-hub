import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/family/family_page.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/member_editor.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The Dashboard's Family Hub card: each person with the details chosen on
/// their profile ("Show on the Dashboard"); tapping one opens the profile.
class FamilyHubCard extends ConsumerWidget {
  const FamilyHubCard({super.key});

  static const title = 'Family';
  static const empty = 'Add your family to see everyone here.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members =
        ref.watch(familyMembersProvider).value ?? const <FamilyMemberRecord>[];
    return PlannerCard(
      title: title,
      icon: AppSection.family.icon,
      action: PlannerCardAction(
        label: 'View family',
        onPressed: () => context.go(AppSection.family.path),
      ),
      child: members.isEmpty
          ? EmptyState(
              icon: AppSection.family.icon,
              message: empty,
              actionLabel: FamilyPage.addLabel,
              onAction: () async {
                final id = await showMemberEditor(context);
                if (id != null && context.mounted) {
                  context.go(FamilyPage.pathOf(id));
                }
              },
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final m in members) FamilyHubRow(member: m)],
            ),
    );
  }
}

/// One person on the Family Hub card. The name always shows; everything
/// else only when chosen on their profile.
class FamilyHubRow extends ConsumerWidget {
  const FamilyHubRow({required this.member, super.key});

  final FamilyMemberRecord member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;
    final shown = member.dashboardFields ?? DashboardField.defaults;
    final facts = memberFacts(member, ref.watch(todayProvider), only: shown);
    final interests = member.interests ?? '';
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      onTap: () => context.go(FamilyPage.pathOf(member.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (shown.contains(DashboardField.photo)) ...[
              MemberAvatar.of(member, size: AppSizes.familyAvatarHub),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name, style: theme.textTheme.titleSmall),
                  if (facts.isNotEmpty)
                    Text(
                      facts.join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  if (shown.contains(DashboardField.interests) &&
                      interests.isNotEmpty)
                    Text(
                      interests,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (shown.contains(DashboardField.activities) &&
                      member.activities.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final a in member.activities)
                            Chip(
                              label: Text(a),
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
