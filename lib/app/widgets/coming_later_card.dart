import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:material_ui/material_ui.dart';

/// A part of a page that a later section fills (meal plan, workouts,
/// water). Shows what will appear here, never sample data.
class ComingLaterCard extends StatelessWidget {
  const ComingLaterCard({
    required this.title,
    required this.icon,
    required this.message,
    super.key,
  });

  static const mealPlan = 'Meal plan';
  static const mealMessage =
      'Your meals for the week will show here once the Meal Planner is ready.';
  static const workoutPlan = 'Workout plan';
  static const workoutMessage =
      'Your workouts for the week will show here once Fitness is ready.';

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => PlannerCard(
    title: title,
    icon: icon,
    child: EmptyState(icon: icon, message: message),
  );
}
