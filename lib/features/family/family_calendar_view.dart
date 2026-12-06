import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/calendar/monthly/monthly_page.dart';
import 'package:life_hub/features/family/domain/family_calendar.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// The Family Calendar: the Monthly page's month, week and agenda views,
/// showing only family items (anything for a family member, birthdays and
/// the Family category), with a chip per person and per type.
class FamilyCalendarView extends ConsumerWidget {
  const FamilyCalendarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => LayoutBuilder(
    builder: (context, constraints) => CalendarBody(
      size: MonthlyPage.layoutFor(constraints.maxWidth),
      scope: familyCalendarScope,
      filterBar: const FamilyFilterChips(),
    ),
  );
}

/// "All", then one chip per family member, then one per type.
class FamilyFilterChips extends ConsumerWidget {
  const FamilyFilterChips({super.key});

  static const all = 'All';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(familyCalendarFiltersProvider);
    final controller = ref.read(familyCalendarFiltersProvider.notifier);
    final members = ref.watch(familyMembersProvider).value ?? const <FamilyMemberRecord>[];
    const gap = SizedBox(width: AppSpacing.sm);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text(all),
            selected: filters.isEmpty,
            onSelected: (_) => controller.showAll(),
          ),
          for (final m in members) ...[
            gap,
            FilterChip(
              avatar: MemberAvatar.of(m, size: AppSizes.familyAvatarSmall),
              label: Text(m.name),
              selected: filters.people.contains(m.id),
              showCheckmark: false,
              onSelected: (_) => controller.togglePerson(m.id),
            ),
          ],
          if (members.isNotEmpty) ...[
            gap,
            const SizedBox(height: AppSizes.familyAvatarSmall, child: VerticalDivider()),
          ],
          for (final k in FamilyEventKind.values) ...[
            gap,
            FilterChip(
              label: Text(k.label),
              selected: filters.kinds.contains(k),
              onSelected: (_) => controller.toggleKind(k),
            ),
          ],
        ],
      ),
    );
  }
}

