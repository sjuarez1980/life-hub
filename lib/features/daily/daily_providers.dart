import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/daily/data/daily_note_repository.dart';
import 'package:life_hub/features/daily/domain/day_plan.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/weekly_providers.dart';

final dailyNoteRepositoryProvider = Provider<DailyNoteRepository>(
  (ref) => DailyNoteRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
  ),
);

/// The name of the category whose tasks are the Daily page's calls and
/// messages.
const callsName = 'Calls';

/// The day the Daily page shows. Starts on today.
class ShownDayController extends Notifier<LocalDate> {
  @override
  LocalDate build() => ref.read(todayProvider);

  /// [by] days forward (negative for back).
  void step(int by) => state = state.addDays(by);

  void show(LocalDate day) => state = day;

  void goToToday() => state = ref.read(todayProvider);
}

final shownDayProvider = NotifierProvider<ShownDayController, LocalDate>(
  ShownDayController.new,
);

/// Everything on the calendar on the shown day.
final shownDayOccurrencesProvider =
    Provider.autoDispose<AsyncValue<List<Occurrence>>>((ref) {
      final day = ref.watch(shownDayProvider);
      return ref.watch(occurrencesProvider((from: day, to: day)));
    });

/// The shown day's notes, or null when nothing is written for it.
final shownDayNoteProvider = StreamProvider.autoDispose<DailyNoteRecord?>(
  (ref) =>
      ref.watch(dailyNoteRepositoryProvider).watch(ref.watch(shownDayProvider)),
);

/// What the day before left as reminders for the shown day.
final remindersForShownDayProvider = StreamProvider.autoDispose<List<String>>(
  (ref) => ref
      .watch(dailyNoteRepositoryProvider)
      .watch(ref.watch(shownDayProvider).addDays(-1))
      .map((note) => note?.tomorrowReminders ?? const []),
);

/// Tasks due on the shown day.
final shownDayTasksProvider = StreamProvider.autoDispose<List<TaskRecord>>(
  (ref) =>
      ref.watch(taskRepositoryProvider).watchDueOn(ref.watch(shownDayProvider)),
);

/// The shown day's Today's Focus.
final shownDayFocusProvider = StreamProvider.autoDispose<List<TaskRecord>>(
  (ref) =>
      ref.watch(taskRepositoryProvider).watchFocus(ref.watch(shownDayProvider)),
);

/// Unfinished tasks from the day before the shown one, not already on the
/// shown day's focus: the "From yesterday" group.
final fromYesterdayProvider = StreamProvider.autoDispose<List<TaskRecord>>((
  ref,
) {
  final day = ref.watch(shownDayProvider);
  final yesterday = day.addDays(-1);
  return ref
      .watch(taskRepositoryProvider)
      .watchOpenBetween(yesterday, yesterday)
      .map(
        (tasks) => [
          for (final t in tasks)
            if (t.focusDate != day) t,
        ],
      );
});

/// The shown day's tasks, sorted into the page's sections.
final shownDaySectionsProvider = Provider.autoDispose<DaySections>((ref) {
  final calls = ref.watch(categoryNamedProvider(callsName));
  final errands = ref.watch(errandsCategoryProvider);
  return DaySections.sort(
    due: ref.watch(shownDayTasksProvider).value ?? const [],
    focus: ref.watch(shownDayFocusProvider).value ?? const [],
    callsCategory: calls?.id,
    errandsCategory: errands?.id,
    undatedCalls: calls == null
        ? const []
        : ref.watch(undatedOpenInCategoryProvider(calls.id)).value ?? const [],
    undatedErrands: errands == null
        ? const []
        : ref.watch(undatedOpenInCategoryProvider(errands.id)).value ??
              const [],
  );
});

/// How much of the shown day's work is done.
final shownDaySnapshotProvider = Provider.autoDispose<DaySnapshot>(
  (ref) => daySnapshot(
    due: ref.watch(shownDayTasksProvider).value ?? const [],
    focus: ref.watch(shownDayFocusProvider).value ?? const [],
  ),
);

/// The hours the schedule shows, from the planner's settings.
final dayHoursProvider = Provider.autoDispose<({int start, int end})>((ref) {
  final s = ref.watch(plannerSettingsProvider).value ?? const PlannerSettings();
  return (start: s.dayStartHour, end: s.dayEndHour);
});
