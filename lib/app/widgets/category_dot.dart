import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/core/domain/priority.dart';
import 'package:material_ui/material_ui.dart';

/// A small colored dot for a category. Screen readers hear the category
/// name, so color is never the only signal.
class CategoryDot extends StatelessWidget {
  const CategoryDot(
    this.category, {
    super.key,
    this.size = AppSizes.categoryDot,
  });

  final PlannerCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return _Dot(
      color: PlannerColors.of(context).category(category),
      size: size,
      semanticLabel: category.label,
    );
  }
}

/// A colored dot showing a priority level.
class PriorityDot extends StatelessWidget {
  const PriorityDot(
    this.priority, {
    super.key,
    this.size = AppSizes.priorityDot,
  });

  final Priority priority;
  final double size;

  @override
  Widget build(BuildContext context) {
    return _Dot(
      color: PlannerColors.of(context).priority(priority),
      size: size,
      semanticLabel: priority.semanticLabel,
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.color,
    required this.size,
    required this.semanticLabel,
  });

  final Color color;
  final double size;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
