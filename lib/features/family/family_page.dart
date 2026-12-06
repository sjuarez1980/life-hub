import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/shell/page_header.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/family/domain/family_logic.dart';
import 'package:life_hub/features/family/family_calendar_view.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/member_detail.dart';
import 'package:life_hub/features/family/member_editor.dart';
import 'package:life_hub/features/family/widgets/family_overview.dart';
import 'package:life_hub/features/family/widgets/family_tools.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The Family page: everyone's profile cards in a grid; a profile opens as
/// its own screen (`/family/<id>`, so the back button returns to the grid).
class FamilyPage extends ConsumerWidget {
  const FamilyPage({this.memberId, this.calendar = false, super.key});

  static const addLabel = 'Add family member';
  static const peopleLabel = 'People';
  static const calendarLabel = 'Calendar';

  /// The route of one profile.
  static String pathOf(String id) => '${AppSection.family.path}/$id';

  /// The route of the Family Calendar.
  static final calendarPath = '${AppSection.family.path}/calendar';

  /// The profile open, from the route.
  final String? memberId;

  /// Shows the Family Calendar instead of the profile cards.
  final bool calendar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = Breakpoints.of(width) == WindowSize.compact ? AppSpacing.md : AppSpacing.lg;
    final id = memberId;
    if (id != null) {
      return Padding(
        padding: EdgeInsets.fromLTRB(pad, AppSpacing.sm, pad, 0),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.familyDetailMaxWidth),
            child: MemberDetail(
              key: ValueKey(id),
              memberId: id,
              onBack: () => context.go(AppSection.family.path),
            ),
          ),
        ),
      );
    }

    Future<void> add() async {
      final created = await showMemberEditor(context);
      if (created != null && context.mounted) context.go(pathOf(created));
    }

    final members = ref.watch(familyMembersProvider);
    final list = members.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          section: AppSection.family,
          actions: [
            if (list != null && list.isNotEmpty)
              FilledButton.icon(
                onPressed: () => unawaited(add()),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text(addLabel),
              ),
          ],
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.people_outline),
                  label: Text(peopleLabel),
                ),
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.calendar_month_outlined),
                  label: Text(calendarLabel),
                ),
              ],
              selected: {calendar},
              onSelectionChanged: (s) =>
                  context.go(s.first ? calendarPath : AppSection.family.path),
            ),
          ),
        ),
        Expanded(
          child: calendar
              ? const FamilyCalendarView()
              : switch (list) {
                  null => const Center(child: CircularProgressIndicator()),
                  [] => Center(
                    child: EmptyState(
                      icon: AppSection.family.icon,
                      message: AppSection.family.emptyMessage,
                      actionLabel: addLabel,
                      onAction: () => unawaited(add()),
                    ),
                  ),
                  final members => CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.md),
                        sliver: const SliverToBoxAdapter(child: FamilyHubOverview()),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.sm),
                        sliver: SliverToBoxAdapter(
                          child: Text(peopleLabel, style: Theme.of(context).textTheme.titleMedium),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.lg),
                        sliver: SliverGrid.builder(
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: AppSizes.familyCardMaxWidth,
                            mainAxisExtent: FamilyCard.height,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                          ),
                          itemCount: members.length,
                          itemBuilder: (context, i) => FamilyCard(
                            member: members[i],
                            onTap: () => context.go(pathOf(members[i].id)),
                          ),
                        ),
                      ),
                    ],
                  ),
                },
        ),
      ],
    );
  }
}

/// The top of the Family page: this week, birthdays and important dates,
/// then the family tools and school information.
class FamilyHubOverview extends StatelessWidget {
  const FamilyHubOverview({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CardColumns(children: [FamilyWeekCard(), UpcomingBirthdaysCard(), ImportantDatesCard()]),
      SizedBox(height: AppSpacing.md),
      CardColumns(maxColumns: 2, children: [FamilyToolsCard(), SchoolInfoCard()]),
    ],
  );
}

/// The short lines under a member's name: nickname, age, grade and school.
List<String> memberFacts(FamilyMemberRecord m, LocalDate today, {Set<DashboardField>? only}) {
  bool shows(DashboardField f) => only == null || only.contains(f);
  final age = m.birthday == null ? null : FamilyDates.ageOn(m.birthday!, today);
  return [
    if (shows(DashboardField.nickname) && (m.nickname ?? '').isNotEmpty) '"${m.nickname}"',
    if (shows(DashboardField.age) && m.showAge && age != null) FamilyDates.ageLabel(age),
    if (shows(DashboardField.grade) && (m.grade ?? '').isNotEmpty) m.grade!,
    if (shows(DashboardField.school) && (m.school ?? '').isNotEmpty) m.school!,
  ];
}

/// One person in the Family grid: photo, name, a few facts and activities.
class FamilyCard extends ConsumerWidget {
  const FamilyCard({required this.member, required this.onTap, super.key});

  static const double height = 200;

  final FamilyMemberRecord member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;
    final facts = memberFacts(member, ref.watch(todayProvider));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MemberAvatar.of(member),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (facts.isNotEmpty)
                          Text(
                            facts.join(' · '),
                            style: theme.textTheme.bodySmall?.copyWith(color: muted),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: member.activities.isEmpty
                    ? Text(
                        'No activities yet',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      )
                    : ClipRect(
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final a in member.activities)
                              Chip(
                                label: Text(a),
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
