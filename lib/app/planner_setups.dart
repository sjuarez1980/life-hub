import 'package:life_hub/core/sync/planner_setup.dart';
import 'package:life_hub/features/daily/data/daily_note_repository.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/data/default_categories.dart';
import 'package:life_hub/features/weekly/data/weekly_plan_repository.dart';

/// Feature setup that runs around the sync engine (see PlannerSetup).
const List<PlannerSetup> plannerSetups = [
  DefaultCategories(),
  UserSettingsSetup(),
  QuickListSetup(),
  WeeklyPlanSetup(),
  DailyNoteSetup(),
];
