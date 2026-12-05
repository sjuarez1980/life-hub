import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';

/// Reads and saves weekly plans: one record per week, worked out from the
/// owner and the week's first day, so two devices planning the same week
/// write the same record (the newer edit wins). Nothing is saved until
/// something is written in the plan.
class WeeklyPlanRepository {
  WeeklyPlanRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// How many top priorities a week has.
  static const priorityCount = 3;

  /// The id of [owner]'s plan for the week starting [weekStart].
  static String idFor(String owner, LocalDate weekStart) =>
      derivedId('weekly-plan:$owner:$weekStart');

  /// The plan for the week starting [weekStart], or null if nothing has
  /// been written for it.
  Stream<WeeklyPlanRecord?> watch(LocalDate weekStart) =>
      _query(weekStart).watchSingleOrNull();

  Future<WeeklyPlanRecord?> find(LocalDate weekStart) =>
      _query(weekStart).getSingleOrNull();

  // Newest first, in case two records ever exist for one week.
  SimpleSelectStatement<$WeeklyPlansTable, WeeklyPlanRecord> _query(
    LocalDate weekStart,
  ) => _db.select(_db.weeklyPlans)
    ..where(
      (p) => p.weekStart.equals(weekStart.toString()) & p.deleted.equals(false),
    )
    ..orderBy([
      (p) => OrderingTerm.desc(p.clientUpdated),
      (p) => OrderingTerm.asc(p.id),
    ])
    ..limit(1);

  /// Always [priorityCount] entries: the saved ones, then empty ones.
  static List<WeeklyPriority> prioritiesOf(WeeklyPlanRecord? plan) => [
    for (var i = 0; i < priorityCount; i++)
      if (plan != null && i < plan.topPriorities.length)
        plan.topPriorities[i]
      else
        const WeeklyPriority(''),
  ];

  /// Changes one priority (0 to 2).
  Future<void> setPriority(
    LocalDate weekStart,
    int index,
    WeeklyPriority priority,
  ) {
    RangeError.checkValueInInterval(index, 0, priorityCount - 1, 'index');
    return _writer.transaction(() async {
      final list = prioritiesOf(await find(weekStart));
      list[index] = priority.copyWith(
        title: priority.title.trim(),
        // An empty line can't be done.
        done: priority.isEmpty ? false : priority.done,
      );
      await _save(weekStart, WeeklyPlansCompanion(topPriorities: Value(list)));
    });
  }

  Future<void> setFocus(LocalDate weekStart, String focus) =>
      _save(weekStart, WeeklyPlansCompanion(focus: Value(_text(focus))));

  Future<void> setNotes(LocalDate weekStart, String notes) =>
      _save(weekStart, WeeklyPlansCompanion(notes: Value(_text(notes))));

  Future<void> setReflection(LocalDate weekStart, String reflection) => _save(
    weekStart,
    WeeklyPlansCompanion(reflection: Value(_text(reflection))),
  );

  static String? _text(String value) =>
      value.trim().isEmpty ? null : value.trim();

  Future<void> _save(LocalDate weekStart, WeeklyPlansCompanion changes) =>
      _writer.transaction(() async {
        final existing = await find(weekStart);
        if (existing != null) {
          await _writer.update(_db.weeklyPlans, existing.id, changes);
        } else {
          await _writer.put(
            _db.weeklyPlans,
            idFor(_writer.ownerId, weekStart),
            changes.copyWith(weekStart: Value(weekStart)),
          );
        }
      });
}

/// Keeps weekly plan ids in step with their owner when a device-only
/// planner moves to an account (see WeeklyPlanRepository.idFor).
class WeeklyPlanSetup implements PlannerSetup {
  const WeeklyPlanSetup();

  @override
  Future<void> plannerReady(PlannerReady ready) async {}

  @override
  Future<void> ownerChanged(
    AppDatabase db, {
    required String from,
    required String to,
  }) async {
    final plans = await db.select(db.weeklyPlans).get();
    for (final plan in plans) {
      final oldId = WeeklyPlanRepository.idFor(from, plan.weekStart);
      if (plan.id != oldId) continue;
      await db.customUpdate(
        'UPDATE weekly_plans SET id = ? WHERE id = ?',
        variables: [
          Variable<String>(WeeklyPlanRepository.idFor(to, plan.weekStart)),
          Variable<String>(oldId),
        ],
        updates: {db.weeklyPlans},
        updateKind: UpdateKind.update,
      );
    }
  }
}
