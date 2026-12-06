import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/family/activity_editor.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// "Practice Tue, Thu 5:30 PM": one weekly time, short.
String slotSummary(BuildContext context, ScheduleSlot slot) {
  const short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final days = [for (final d in slot.days) short[d - 1]].join(', ');
  final start = slot.startTime;
  final time = start == null ? 'all day' : EditorFormat.time(context, start);
  return '${slot.kind.label} $days $time';
}

/// Whether [today] is inside [activity]'s season.
bool inSeason(ActivityRecord activity, LocalDate today) =>
    !today.isBefore(activity.seasonStart) && !today.isAfter(activity.seasonEnd);

/// A profile's activity seasons, with Add season.
class ActivitySeasonsCard extends ConsumerWidget {
  const ActivitySeasonsCard({required this.member, super.key});

  final FamilyMemberRecord member;

  static const title = 'Seasons';
  static const addLabel = 'Add season';
  static const empty =
      'Add a season (Baseball, March to May) and its weekly practices and '
      'games go on the calendar.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seasons =
        ref.watch(personActivitiesProvider(member.id)).value ??
        const <ActivityRecord>[];
    return PlannerCard(
      title: title,
      icon: Icons.event_repeat_outlined,
      action: PlannerCardAction(
        label: addLabel,
        onPressed: () =>
            unawaited(showActivityEditor(context, personId: member.id)),
      ),
      child: seasons.isEmpty
          ? const Text(empty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final a in seasons) SeasonTile(activity: a)],
            ),
    );
  }
}

/// One season: name, dates, weekly times, coach and packing list.
class SeasonTile extends ConsumerWidget {
  const SeasonTile({required this.activity, super.key});

  final ActivityRecord activity;

  static const current = 'In season';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = PlannerColors.of(context).mutedText;
    final today = ref.watch(todayProvider);
    final lists = ref.watch(listsProvider).value ?? const <ListRecord>[];
    final packing = lists
        .where((l) => l.id == activity.packingListId)
        .firstOrNull;
    final coach = activity.coach;
    final lines = [
      '${EditorFormat.date(activity.seasonStart)} – '
          '${EditorFormat.date(activity.seasonEnd)}',
      for (final s in activity.schedule) slotSummary(context, s),
      if ((activity.location ?? '').isNotEmpty) activity.location!,
    ];
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      onTap: () => unawaited(
        showActivityEditor(
          context,
          personId: activity.personId ?? '',
          activity: activity,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(activity.name, style: theme.textTheme.titleSmall),
                ),
                if (inSeason(activity, today))
                  const Chip(
                    label: Text(current),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
              ],
            ),
            for (final line in lines)
              Text(
                line,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            if (coach != null && coach.name.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        'Coach: ${coach.name}',
                        if (coach.role.isNotEmpty) coach.role,
                        if (coach.phone.isNotEmpty) coach.phone,
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ),
                  if (coach.phone.isNotEmpty)
                    IconButton(
                      tooltip: 'Copy coach phone',
                      icon: const Icon(Icons.copy, size: AppSizes.iconSm),
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: coach.phone),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                            const SnackBar(content: Text('Phone number copied.')),
                          );
                        }
                      },
                    ),
                ],
              ),
            if (packing != null)
              TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () =>
                    context.go('${AppSection.lists.path}/${packing.id}'),
                icon: const Icon(Icons.luggage_outlined, size: AppSizes.iconSm),
                label: Text(packing.name),
              ),
          ],
        ),
      ),
    );
  }
}
