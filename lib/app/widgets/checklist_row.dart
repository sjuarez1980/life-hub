import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/core/domain/priority.dart';
import 'package:material_ui/material_ui.dart';

/// One checklist line: round checkbox, text, optional time and priority dot.
/// The whole row is tappable.
class ChecklistRow extends StatelessWidget {
  const ChecklistRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.time,
    this.priority,
  });

  final String label;
  final bool checked;

  /// Called with the new value. Null disables the row.
  final ValueChanged<bool>? onChanged;

  /// Already-formatted time, e.g. "5:00 PM".
  final String? time;
  final Priority? priority;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final planner = PlannerColors.of(context);
    final onChanged = this.onChanged;
    final time = this.time;
    final priority = this.priority;

    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged(!checked),
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Row(
            children: [
              Checkbox(
                value: checked,
                onChanged: onChanged == null
                    ? null
                    : (value) => onChanged(value ?? false),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyLarge?.copyWith(
                    decoration: checked ? TextDecoration.lineThrough : null,
                    color: checked ? planner.mutedText : null,
                  ),
                ),
              ),
              if (time != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Text(
                  time,
                  style: textTheme.labelMedium?.copyWith(
                    color: planner.mutedText,
                  ),
                ),
              ],
              if (priority != null) ...[
                const SizedBox(width: AppSpacing.sm),
                PriorityDot(priority),
              ],
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
