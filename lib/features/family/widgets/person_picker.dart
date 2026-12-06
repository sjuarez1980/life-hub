import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// "For: Corbin": who a task or event is for. Hidden until the Family page
/// has someone in it (unless [value] already names someone).
class PersonPicker extends ConsumerWidget {
  const PersonPicker({required this.value, required this.onChanged, super.key});

  static const label = 'For';
  static const noOne = 'No one';

  /// The family member's id, or null for no one.
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members =
        ref.watch(familyMembersProvider).value ?? const <FamilyMemberRecord>[];
    if (members.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(label),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: const Text(noOne),
              selected: value == null || !members.any((m) => m.id == value),
              onSelected: (_) => onChanged(null),
            ),
            for (final m in members)
              ChoiceChip(
                avatar: MemberAvatar.of(m, size: AppSizes.familyAvatarSmall),
                label: Text(
                  m.nickname?.isNotEmpty ?? false
                      ? '${m.name} (${m.nickname})'
                      : m.name,
                ),
                selected: value == m.id,
                onSelected: (_) => onChanged(m.id),
              ),
          ],
        ),
      ],
    );
  }
}
