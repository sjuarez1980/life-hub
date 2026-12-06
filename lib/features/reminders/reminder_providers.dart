import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/reminders/local_notification_scheduler.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';
import 'package:life_hub/features/reminders/reminder_service.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

/// Android schedules reminders; the web (and anything else) shows them
/// only in the reminder center.
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? LocalNotificationScheduler()
      : const NoReminderScheduler(),
);

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => ReminderService(ref.watch(reminderSchedulerProvider)),
);

/// Whether this device may show reminders, and asking for it.
class ReminderPermissionController extends AsyncNotifier<ReminderPermission> {
  ReminderScheduler get _scheduler => ref.read(reminderSchedulerProvider);

  @override
  Future<ReminderPermission> build() => ref.watch(reminderSchedulerProvider).permission();

  /// Asks the phone (after the explanation has been shown).
  Future<ReminderPermission> request() async {
    final result = await _scheduler.requestPermission();
    state = AsyncData(result);
    ref.invalidate(exactRemindersProvider);
    return result;
  }

  /// "Not now": don't ask again on its own.
  Future<void> notNow() async {
    await _scheduler.markAsked();
    state = AsyncData(await _scheduler.permission());
  }

  /// Checks again (the person may have changed it in the phone's settings).
  Future<void> refresh() async {
    state = AsyncData(await _scheduler.permission());
    ref.invalidate(exactRemindersProvider);
  }
}

final reminderPermissionProvider =
    AsyncNotifierProvider<ReminderPermissionController, ReminderPermission>(
      ReminderPermissionController.new,
    );

/// Whether reminders ring at the exact minute here.
final exactRemindersProvider = FutureProvider<bool>(
  (ref) => ref.watch(reminderSchedulerProvider).canScheduleExact(),
);

/// "Now", again every [every]: lists of what is coming up move on with it.
final nowTickProvider = StreamProvider.autoDispose.family<DateTime, Duration>((ref, every) async* {
  final clock = ref.watch(clockProvider);
  yield clock();
  yield* Stream<DateTime>.periodic(every, (_) => clock());
});

/// The planner settings, tasks, events and family birthdays reminders are
/// worked out from,
/// or the first error or loading state among them.
AsyncValue<(PlannerSettings, List<TaskRecord>, List<EventRecord>, List<FamilyMemberRecord>)>
_inputs(Ref ref) {
  final settings = ref.watch(plannerSettingsProvider);
  final tasks = ref.watch(allTasksProvider);
  final events = ref.watch(allEventsProvider);
  final members = ref.watch(familyMembersProvider);
  for (final v in [settings, tasks, events, members]) {
    if (v.hasError) return AsyncValue.error(v.error!, v.stackTrace!);
  }
  final (s, t, e, m) = (settings.value, tasks.value, events.value, members.value);
  if (s == null || t == null || e == null || m == null) return const AsyncValue.loading();
  return AsyncValue.data((s, t, e, m));
}

/// The reminders to hand to the phone, worked out again when tasks,
/// events or settings change, and every hour as time moves on.
final scheduledRemindersProvider = Provider.autoDispose<AsyncValue<List<PlannedReminder>>>((ref) {
  final now = ref.watch(nowTickProvider(const Duration(hours: 1))).value;
  return _inputs(ref).whenData(
    (v) => now == null
        ? const <PlannedReminder>[]
        : ReminderPlanner(v.$1).plan(tasks: v.$2, events: v.$3, members: v.$4, now: now),
  );
});

/// What the reminder center shows.
class ReminderCenterData {
  const ReminderCenterData({required this.overdue, required this.upcoming});

  /// Open tasks past their due time.
  final List<OverdueTask> overdue;

  /// The next reminder of each task and event in the coming week (and the
  /// planning prompts), soonest first.
  final List<PlannedReminder> upcoming;

  static const empty = ReminderCenterData(overdue: [], upcoming: []);
}

/// How far ahead the reminder center looks.
const reminderCenterDays = 7;

/// The reminder center's lists, kept current minute by minute.
final reminderCenterProvider = Provider.autoDispose<AsyncValue<ReminderCenterData>>((ref) {
  final now = ref.watch(nowTickProvider(const Duration(minutes: 1))).value;
  return _inputs(ref).whenData((v) {
    if (now == null) return ReminderCenterData.empty;
    final planner = ReminderPlanner(v.$1);
    final seen = <String>{};
    final upcoming = [
      for (final r in planner.plan(
        tasks: v.$2,
        events: v.$3,
        members: v.$4,
        now: now,
        ahead: const Duration(days: reminderCenterDays),
      ))
        // One line per task or event occurrence: its next reminder.
        if (seen.add(r.sourceId == null ? r.key : '${r.sourceId}:${r.occurrenceDate}')) r,
    ];
    return ReminderCenterData(overdue: planner.overdue(v.$2, now), upcoming: upcoming);
  });
});
