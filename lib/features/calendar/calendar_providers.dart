import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

/// A calendar date range, both ends included.
typedef DateRange = ({LocalDate from, LocalDate to});

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => EventRepository(ref.watch(appDatabaseProvider), ref.watch(localWriterProvider)),
);

final userSettingsRepositoryProvider = Provider<UserSettingsRepository>(
  (ref) => UserSettingsRepository(ref.watch(appDatabaseProvider), ref.watch(localWriterProvider)),
);

/// The planner's settings (time zone, US holidays), with defaults until
/// they are saved.
final plannerSettingsProvider = StreamProvider.autoDispose<PlannerSettings>(
  (ref) => ref.watch(userSettingsRepositoryProvider).watch(),
);

/// Events that may appear in a range (see EventRepository.watchForRange).
final eventsForRangeProvider = StreamProvider.autoDispose.family<List<EventRecord>, DateRange>(
  (ref, range) => ref.watch(eventRepositoryProvider).watchForRange(range.from, range.to),
);

/// Everything on the calendar in a range: event occurrences, dated tasks,
/// family birthdays, home maintenance due days and (when turned on) US
/// holidays, in the planner's time zone.
final occurrencesProvider = Provider.autoDispose.family<AsyncValue<List<Occurrence>>, DateRange>((
  ref,
  range,
) {
  final settings = ref.watch(plannerSettingsProvider);
  final events = ref.watch(eventsForRangeProvider(range));
  final tasks = ref.watch(tasksDueBetweenProvider(range));
  final members = ref.watch(familyMembersProvider);
  final upkeep = ref.watch(maintenanceItemsProvider);
  for (final value in [settings, events, tasks, members, upkeep]) {
    if (value.hasError) return AsyncValue.error(value.error!, value.stackTrace!);
  }
  final s = settings.value;
  final e = events.value;
  final t = tasks.value;
  final m = members.value;
  final u = upkeep.value;
  if (s == null || e == null || t == null || m == null || u == null) {
    return const AsyncValue.loading();
  }
  return AsyncValue.data(
    OccurrenceService(displayZone: s.timeZone).expand(
      from: range.from,
      to: range.to,
      events: e,
      tasks: t,
      holidays: s.showUsHolidays,
      birthdays: m,
      maintenance: u,
      today: ref.watch(todayProvider),
    ),
  );
});

/// Timed events that overlap, per day in a range.
final conflictsProvider = Provider.autoDispose.family<List<Conflict>, DateRange>((ref, range) {
  final occurrences = ref.watch(occurrencesProvider(range)).value ?? const [];
  return OccurrenceService.conflicts(occurrences, range.from, range.to);
});

/// Every event, newest first (for linking a note to one).
final allEventsProvider = StreamProvider.autoDispose<List<EventRecord>>(
  (ref) => ref.watch(eventRepositoryProvider).watchAll(),
);
