import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';

/// A phone's notification scheduler, in memory: records what is scheduled
/// and cancelled, and answers permission questions as the test sets up.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({
    this.permissionNow = ReminderPermission.notAsked,
    this.answer = ReminderPermission.granted,
    this.exact = true,
    this.supported = true,
  });

  @override
  final bool supported;

  /// What [permission] reports.
  ReminderPermission permissionNow;

  /// What the person answers when asked.
  ReminderPermission answer;

  /// Whether exact alarms are allowed.
  bool exact;

  int requests = 0;
  int exactRequests = 0;
  bool asked = false;

  /// What the phone holds, by id.
  final held = <int, ({PlannedReminder reminder, bool private, bool exact, String signature})>{};
  final scheduled = <PlannedReminder>[];
  final cancelled = <int>[];

  /// The keys of what the phone holds, sorted.
  List<String> get heldKeys => [for (final h in held.values) h.reminder.key]..sort();

  void clearLog() {
    scheduled.clear();
    cancelled.clear();
  }

  @override
  Future<ReminderPermission> permission() async {
    if (permissionNow == ReminderPermission.notAsked && asked) return ReminderPermission.denied;
    return permissionNow;
  }

  @override
  Future<ReminderPermission> requestPermission() async {
    requests++;
    asked = true;
    permissionNow = answer;
    return answer;
  }

  @override
  Future<void> markAsked() async => asked = true;

  @override
  Future<bool> canScheduleExact() async => exact;

  @override
  Future<void> requestExact() async {
    exactRequests++;
  }

  @override
  Future<List<ScheduledReminder>> pending() async => [
    for (final MapEntry(:key, :value) in held.entries) (id: key, signature: value.signature),
  ];

  @override
  Future<void> schedule(
    PlannedReminder reminder, {
    required bool private,
    required bool exact,
  }) async {
    scheduled.add(reminder);
    held[reminder.id] = (
      reminder: reminder,
      private: private,
      exact: exact,
      signature: reminderSignature(reminder, private: private, exact: exact),
    );
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    held.remove(id);
  }
}
