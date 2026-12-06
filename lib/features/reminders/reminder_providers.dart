import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/household/routine_providers.dart';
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

/// What reminders are worked out from.
typedef ReminderInputs = ({
  PlannerSettings settings,
  List<TaskRecord> tasks,
  List<EventRecord> events,
  List<FamilyMemberRecord> members,
  List<MaintenanceItemRecord> maintenance,
  List<InventoryItemRecord> inventory,
});

/// The planner settings, tasks, events, family birthdays, maintenance
/// items and inventory reminders are worked out from, or the first error
/// or loading state among them.
AsyncValue<ReminderInputs> _inputs(Ref ref) {
  final settings = ref.watch(plannerSettingsProvider);
  final tasks = ref.watch(allTasksProvider);
  final events = ref.watch(allEventsProvider);
  final members = ref.watch(familyMembersProvider);
  final upkeep = ref.watch(maintenanceItemsProvider);
  final owned = ref.watch(inventoryItemsProvider);
  for (final v in [settings, tasks, events, members, upkeep, owned]) {
    if (v.hasError) return AsyncValue.error(v.error!, v.stackTrace!);
  }
  final (s, t, e, m, u) = (settings.value, tasks.value, events.value, members.value, upkeep.value);
  final o = owned.value;
  if (s == null || t == null || e == null || m == null || u == null || o == null) {
    return const AsyncValue.loading();
  }
  return AsyncValue.data((
    settings: s,
    tasks: t,
    events: e,
    members: m,
    maintenance: u,
    inventory: o,
  ));
}

/// The reminders to hand to the phone, worked out again when tasks,
/// events or settings change, and every hour as time moves on.
final scheduledRemindersProvider = Provider.autoDispose<AsyncValue<List<PlannedReminder>>>((ref) {
  final now = ref.watch(nowTickProvider(const Duration(hours: 1))).value;
  return _inputs(ref).whenData(
    (v) => now == null
        ? const <PlannedReminder>[]
        : ReminderPlanner(v.settings).plan(
            tasks: v.tasks,
            events: v.events,
            members: v.members,
            maintenance: v.maintenance,
            inventory: v.inventory,
            now: now,
          ),
  );
});

/// What the reminder center shows.
class ReminderCenterData {
  const ReminderCenterData({
    required this.overdue,
    required this.upcoming,
    this.overdueMaintenance = const [],
    this.warrantiesEnding = const [],
  });

  /// Open tasks past their due time.
  final List<OverdueTask> overdue;

  /// Maintenance items past their due day.
  final List<MaintenanceItemRecord> overdueMaintenance;

  /// Inventory items whose warranty ends in the next 30 days (when the
  /// inventory is on).
  final List<InventoryItemRecord> warrantiesEnding;

  /// How many things are overdue: the bell's badge.
  int get overdueCount => overdue.length + overdueMaintenance.length;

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
    final planner = ReminderPlanner(v.settings);
    final seen = <String>{};
    final upcoming = [
      for (final r in planner.plan(
        tasks: v.tasks,
        events: v.events,
        members: v.members,
        maintenance: v.maintenance,
        inventory: v.inventory,
        now: now,
        ahead: const Duration(days: reminderCenterDays),
      ))
        // One line per task or event occurrence: its next reminder.
        if (seen.add(r.sourceId == null ? r.key : '${r.sourceId}:${r.occurrenceDate}')) r,
    ];
    return ReminderCenterData(
      overdue: planner.overdue(v.tasks, now),
      upcoming: upcoming,
      overdueMaintenance: planner.overdueMaintenance(v.maintenance, now),
      warrantiesEnding: planner.warrantiesEnding(v.inventory, now),
    );
  });
});
