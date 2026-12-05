import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';

/// What one [ReminderService.apply] did.
class ReminderSyncResult {
  const ReminderSyncResult({this.scheduled = 0, this.cancelled = 0, this.blocked = false});

  /// Reminders handed to the phone (new or changed).
  final int scheduled;

  /// Reminders taken back (deleted, completed, moved out of the window,
  /// turned off).
  final int cancelled;

  /// Nothing could be scheduled: no permission, or no scheduling here.
  final bool blocked;

  @override
  String toString() => 'ReminderSyncResult(+$scheduled −$cancelled${blocked ? ', blocked' : ''})';
}

/// Keeps the phone's scheduled reminders the same as the plan: schedules
/// new and changed ones and cancels the rest. It compares with what the
/// phone reports holding, so it needs no memory of its own and is right
/// after a restart too. Runs one at a time.
class ReminderService {
  ReminderService(this._scheduler);

  final ReminderScheduler _scheduler;
  Future<ReminderSyncResult> _last = Future.value(const ReminderSyncResult());

  /// Makes the phone hold [plan] (its first [ReminderPlanner.maxScheduled]
  /// reminders). [private] hides what reminders are about on the lock
  /// screen.
  Future<ReminderSyncResult> apply(List<PlannedReminder> plan, {required bool private}) {
    final run = _last.then(
      (_) => _apply(plan, private: private),
      onError: (_) => _apply(plan, private: private),
    );
    _last = run;
    return run;
  }

  Future<ReminderSyncResult> _apply(List<PlannedReminder> plan, {required bool private}) async {
    if (!_scheduler.supported) return const ReminderSyncResult(blocked: true);
    if (await _scheduler.permission() != ReminderPermission.granted) {
      return const ReminderSyncResult(blocked: true);
    }
    final exact = await _scheduler.canScheduleExact();
    final wanted = {for (final r in ReminderPlanner.toSchedule(plan)) r.id: r};
    final held = {for (final p in await _scheduler.pending()) p.id: p.signature};
    var cancelled = 0;
    for (final id in held.keys) {
      if (!wanted.containsKey(id)) {
        await _scheduler.cancel(id);
        cancelled++;
      }
    }
    var scheduled = 0;
    for (final r in wanted.values) {
      final signature = reminderSignature(r, private: private, exact: exact);
      if (held[r.id] == signature) continue;
      await _scheduler.schedule(r, private: private, exact: exact);
      scheduled++;
    }
    return ReminderSyncResult(scheduled: scheduled, cancelled: cancelled);
  }
}
