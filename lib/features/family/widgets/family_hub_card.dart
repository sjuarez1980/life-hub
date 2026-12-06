import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/family/domain/family_hub.dart';
import 'package:life_hub/features/family/domain/family_logic.dart';
import 'package:life_hub/features/family/family_page.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/member_editor.dart';
import 'package:life_hub/features/family/widgets/family_overview.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The lines under a name on the Family Hub card, from the details chosen
/// on the profile: age and grade ("9 yrs • 4th Grade"), then school.
List<String> hubFacts(FamilyMemberRecord m, LocalDate today, Set<DashboardField> shown) {
  final age = m.birthday == null ? null : FamilyDates.ageOn(m.birthday!, today);
  return [
    if (shown.contains(DashboardField.age) && m.showAge && age != null) shortAgeLabel(age),
    if (shown.contains(DashboardField.grade) && (m.grade ?? '').isNotEmpty) m.grade!,
    if (shown.contains(DashboardField.school) && (m.school ?? '').isNotEmpty) m.school!,
  ];
}

/// "Corbin (Boob)" when the nickname is chosen, otherwise "Corbin".
String hubName(FamilyMemberRecord m, Set<DashboardField> shown) =>
    shown.contains(DashboardField.nickname) && (m.nickname ?? '').isNotEmpty
    ? '${m.name} (${m.nickname})'
    : m.name;

/// The Dashboard's Family Hub card: each person chosen in Customize, with
/// the details chosen on their profile and a chevron to the profile, then
/// View Family Calendar.
class FamilyHubCard extends ConsumerWidget {
  const FamilyHubCard({super.key});

  static const title = 'Family Hub';
  static const empty = 'Add your family to see everyone here.';
  static const everyoneHidden = 'No one is chosen to show. Pick who shows with Customize.';
  static const calendarLabel = 'View Family Calendar';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(familyMembersProvider).value ?? const <FamilyMemberRecord>[];
    final layout = ref.watch(plannerSettingsProvider).value?.dashboardLayout;
    final shown = [
      for (final m in members)
        if (layout?.showsMember(m.id) ?? true) m,
    ];
    return PlannerCard(
      title: title,
      icon: AppSection.family.icon,
      tone: PlannerCardTone.blush,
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
              children: [
                if (shown.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Text(everyoneHidden),
                  ),
                for (final m in shown) FamilyHubRow(member: m),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.tonalIcon(
                  onPressed: () => openFamilyCalendar(context, ref, day: ref.read(todayProvider)),
                  icon: const Icon(Icons.arrow_forward),
                  iconAlignment: IconAlignment.end,
                  label: const Text(calendarLabel),
                ),
              ],
            ),
    );
  }
}

/// One person on the Family Hub card. The name always shows; everything
/// else only when chosen on their profile. Tapping opens the profile.
class FamilyHubRow extends ConsumerWidget {
  const FamilyHubRow({required this.member, super.key});

  final FamilyMemberRecord member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final onCard = planner.onHighlight;
    final detail = theme.textTheme.bodySmall?.copyWith(color: onCard);
    final shown = member.dashboardFields ?? DashboardField.defaults;
    final facts = hubFacts(member, ref.watch(todayProvider), shown);
    final activities = shown.contains(DashboardField.activities)
        ? ref.watch(currentActivitiesProvider)[member.id] ?? member.activities
        : const <String>[];
    final interests = shown.contains(DashboardField.interests) ? member.interests ?? '' : '';
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        onTap: () => context.go(FamilyPage.pathOf(member.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              if (shown.contains(DashboardField.photo)) ...[
                MemberAvatar.of(member, size: AppSizes.familyAvatarHub),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hubName(member, shown),
                      style: theme.textTheme.titleSmall?.copyWith(color: onCard),
                    ),
                    if (facts.isNotEmpty) Text(facts.join(' • '), style: detail),
                    if (activities.isNotEmpty)
                      Text(
                        activities.join(' • '),
                        style: detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (interests.isNotEmpty)
                      Text(interests, style: detail, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: onCard, semanticLabel: 'Open profile'),
            ],
          ),
        ),
      ),
    );
  }
}
