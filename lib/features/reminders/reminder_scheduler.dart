import 'package:life_hub/features/reminders/domain/reminder_planner.dart';

/// Whether this device may show reminders.
enum ReminderPermission {
  /// Notifications are allowed.
  granted,

  /// Not asked yet: ask, with an explanation first.
  notAsked,

  /// Asked, and the answer was no (or they were turned off in the phone's
  /// settings). Reminders still show in the reminder center.
  denied,

  /// This platform has no scheduled notifications (the web).
  unsupported,
}

/// A reminder the phone already has, as [ReminderScheduler.pending] reports
/// it: its id and the [signature] it was scheduled with.
typedef ScheduledReminder = ({int id, String? signature});

/// Hands reminders to the phone. The Android version uses
/// flutter_local_notifications; tests use a fake; the web has none.
abstract interface class ReminderScheduler {
  bool get supported;

  Future<ReminderPermission> permission();

  /// Asks the phone for permission to notify and, when that is given, to
  /// ring at exact times. Returns the permission afterwards.
  Future<ReminderPermission> requestPermission();

  /// Remembers that the person said "Not now": the explanation isn't shown
  /// again on its own (Settings and the reminder center can still turn
  /// reminders on).
  Future<void> markAsked();

  /// Whether reminders can ring at the exact minute (otherwise the phone
  /// may delay them a little to save battery).
  Future<bool> canScheduleExact();

  /// Asks for exact timing again (opens the phone's setting).
  Future<void> requestExact();

  /// The reminders the phone is holding.
  Future<List<ScheduledReminder>> pending();

  /// Schedules [reminder] (replacing one with the same id). [private]
  /// hides what it is about on the lock screen; [exact] picks exact timing.
  Future<void> schedule(PlannedReminder reminder, {required bool private, required bool exact});

  Future<void> cancel(int id);
}

/// What a reminder was scheduled with: when it changes the reminder is
/// scheduled again.
String reminderSignature(PlannedReminder r, {required bool private, required bool exact}) =>
    '${r.key}|${r.at.toUtc().toIso8601String()}|${r.title}|${r.body}|'
    '${private ? 'p' : '-'}${exact ? 'x' : '-'}';

/// No scheduled notifications (the web): reminders show only in the
/// reminder center.
class NoReminderScheduler implements ReminderScheduler {
  const NoReminderScheduler();

  @override
  bool get supported => false;

  @override
  Future<ReminderPermission> permission() async => ReminderPermission.unsupported;

  @override
  Future<ReminderPermission> requestPermission() async => ReminderPermission.unsupported;

  @override
  Future<void> markAsked() async {}

  @override
  Future<bool> canScheduleExact() async => false;

  @override
  Future<void> requestExact() async {}

  @override
  Future<List<ScheduledReminder>> pending() async => const [];

  @override
  Future<void> schedule(
    PlannedReminder reminder, {
    required bool private,
    required bool exact,
  }) async {}

  @override
  Future<void> cancel(int id) async {}
}
