import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:timezone/timezone.dart' as tz;

/// One reminder to show at [at]: for a task, an event occurrence, or a
/// planning prompt.
class PlannedReminder {
  const PlannedReminder({
    required this.key,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    this.itemAt,
    this.allDay = false,
    this.minutesBefore = 0,
    this.sourceId,
    this.occurrenceDate,
  });

  /// Unique and stable: kind, item id, occurrence date and minutes before.
  final String key;
  final ReminderKind kind;

  /// When it goes off.
  final tz.TZDateTime at;

  /// What it is about, and when that is ("Today at 4:00 PM").
  final String title;
  final String body;

  /// When the task is due or the event starts; null for prompts.
  final tz.TZDateTime? itemAt;
  final bool allDay;
  final int minutesBefore;

  /// The task or event id; null for prompts.
  final String? sourceId;
  final LocalDate? occurrenceDate;

  /// The notification id: a stable 31-bit number worked out from [key].
  int get id => notificationId(key);

  /// A stable positive 31-bit id for [key] (FNV-1a).
  static int notificationId(String key) {
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }

  @override
  String toString() => 'PlannedReminder($key at ${at.toIso8601String()}: $title — $body)';
}

/// An open task whose due time has passed.
class OverdueTask {
  const OverdueTask(this.task, this.due);

  final TaskRecord task;

  /// The end of its due date (09:00 for tasks with no time) or its time.
  final tz.TZDateTime due;
}

/// Works out which reminders are coming up from the tasks, events and
/// settings. Pure: the same inputs give the same reminders, so tests can
/// check it directly and the reminder service can compare what is
/// scheduled with what should be.
class ReminderPlanner {
  ReminderPlanner(this.settings) : _zone = TimeZones.location(settings.timeZone);

  final PlannerSettings settings;
  final tz.Location _zone;

  /// The hour reminders for all-day events and tasks with no time count
  /// from: 9 AM on the day.
  static const allDayHour = 9;

  /// How far ahead reminders are scheduled. The service plans again each
  /// time the app opens and every hour, so the window keeps moving.
  static const window = Duration(days: 14);

  /// The most reminders handed to the phone at once.
  static const maxScheduled = 64;

  tz.TZDateTime _localAt(LocalDate day, int hour, [int minute = 0]) =>
      tz.TZDateTime(_zone, day.year, day.month, day.day, hour, minute);

  /// Reminders that go off after [now] and within [window], soonest first,
  /// for open tasks and events with reminders, and the planning prompts
  /// that are turned on. Kinds turned off in the settings are left out.
  List<PlannedReminder> plan({
    required Iterable<TaskRecord> tasks,
    required Iterable<EventRecord> events,
    required DateTime now,
    Iterable<FamilyMemberRecord> members = const [],
    Iterable<MaintenanceItemRecord> maintenance = const [],
    Iterable<InventoryItemRecord> inventory = const [],
    Duration ahead = window,
  }) {
    final from = tz.TZDateTime.from(now, _zone);
    final until = from.add(ahead);
    final out = [
      for (final r in _itemReminders(tasks, events, members, from, until))
        if (r.at.isAfter(from) && !r.at.isAfter(until)) r,
      for (final r in _maintenanceReminders(maintenance, from))
        if (r.at.isAfter(from) && !r.at.isAfter(until)) r,
      for (final r in _warrantyReminders(inventory))
        if (r.at.isAfter(from) && !r.at.isAfter(until)) r,
      ..._prompts(from, until),
    ]..sort((a, b) => a.at.compareTo(b.at) != 0 ? a.at.compareTo(b.at) : a.key.compareTo(b.key));
    return out;
  }

  /// The first [maxScheduled] of [plan]: what the phone is given.
  static List<PlannedReminder> toSchedule(List<PlannedReminder> plan) =>
      plan.length <= maxScheduled ? plan : plan.sublist(0, maxScheduled);

  Iterable<PlannedReminder> _itemReminders(
    Iterable<TaskRecord> tasks,
    Iterable<EventRecord> events,
    Iterable<FamilyMemberRecord> members,
    tz.TZDateTime from,
    tz.TZDateTime until,
  ) sync* {
    final birthdays = [
      for (final m in members)
        if (!m.deleted && m.birthday != null && m.birthdayReminder != null) m,
    ];
    final today = LocalDate(from.year, from.month, from.day);
    final last = LocalDate(until.year, until.month, until.day);
    // A reminder a day or more ahead of its item: look past the window's
    // end for items whose reminders fall inside it.
    final longest = [
      for (final t in tasks) ...t.reminderMinutes,
      for (final e in events) ...e.reminderMinutes,
      for (final m in birthdays) m.birthdayReminder!,
    ].fold<int>(0, (a, b) => b > a ? b : a);
    final occurrences = OccurrenceService(displayZone: settings.timeZone).expand(
      from: today.addDays(-1),
      to: last.addDays(longest ~/ (24 * 60) + 1),
      events: [
        for (final e in events)
          if (!e.deleted) e,
      ],
      tasks: [
        for (final t in tasks)
          if (!t.deleted && t.status.isOpen && t.reminderMinutes.isNotEmpty) t,
      ],
      birthdays: birthdays,
    );
    for (final o in occurrences) {
      final birthday = o.member?.birthdayReminder;
      final minutes =
          o.task?.reminderMinutes ??
          o.event?.reminderMinutes ??
          (birthday == null ? const <int>[] : [birthday]);
      if (minutes.isEmpty) continue;
      final kind = switch (o.kind) {
        OccurrenceKind.task => ReminderKind.task,
        OccurrenceKind.birthday => ReminderKind.birthday,
        _ => switch (o.event?.linkedType) {
          LinkedType.appointment => ReminderKind.appointment,
          LinkedType.bill => ReminderKind.bill,
          _ => ReminderKind.event,
        },
      };
      if (!settings.notifications.isOn(kind)) continue;
      final itemAt = o.start ?? _localAt(o.firstDay, allDayHour);
      for (final m in minutes.toSet()) {
        yield PlannedReminder(
          key: '${o.kind.name}:${o.sourceId}:${o.occurrenceDate}:$m',
          kind: kind,
          at: itemAt.subtract(Duration(minutes: m)),
          title: o.title,
          body: describe(o.kind, itemAt, allDay: o.allDay, now: from),
          itemAt: itemAt,
          allDay: o.allDay,
          minutesBefore: m,
          sourceId: o.sourceId,
          occurrenceDate: o.occurrenceDate,
        );
      }
    }
  }

  /// One reminder per maintenance item, at [allDayHour] on its next due
  /// day (not for the later days the calendar shows on its schedule).
  Iterable<PlannedReminder> _maintenanceReminders(
    Iterable<MaintenanceItemRecord> items,
    tz.TZDateTime from,
  ) sync* {
    if (!settings.notifications.isOn(ReminderKind.maintenance)) return;
    for (final item in items) {
      final due = item.nextDue;
      if (item.deleted || due == null) continue;
      final at = _localAt(due, allDayHour);
      yield PlannedReminder(
        key: 'maintenance:${item.id}:$due:0',
        kind: ReminderKind.maintenance,
        at: at,
        title: item.name,
        body: describe(OccurrenceKind.task, at, allDay: true, now: from),
        itemAt: at,
        allDay: true,
        sourceId: item.id,
        occurrenceDate: due,
      );
    }
  }

  /// One reminder per inventory item with a warranty, at [allDayHour]
  /// [warrantyNoticeDays] days before it ends. Only while the inventory is
  /// turned on in the settings.
  Iterable<PlannedReminder> _warrantyReminders(Iterable<InventoryItemRecord> items) sync* {
    if (!settings.showInventory || !settings.notifications.isOn(ReminderKind.warranty)) return;
    for (final item in items) {
      final end = item.warrantyEnd;
      if (item.deleted || end == null) continue;
      final day = end.addDays(-warrantyNoticeDays);
      final at = _localAt(day, allDayHour);
      yield PlannedReminder(
        key: 'warranty:${item.id}:$end:0',
        kind: ReminderKind.warranty,
        at: at,
        title: item.name,
        body: 'Warranty ends in $warrantyNoticeDays days, on ${EditorDates.short(end)}',
        itemAt: at,
        allDay: true,
        sourceId: item.id,
        occurrenceDate: end,
      );
    }
  }

  Iterable<PlannedReminder> _prompts(tz.TZDateTime from, tz.TZDateTime until) sync* {
    final hour = settings.dayStartHour.clamp(0, 23);
    final first = LocalDate(from.year, from.month, from.day);
    for (var day = first; !_localAt(day, 0).isAfter(until); day = day.addDays(1)) {
      final at = _localAt(day, hour);
      if (!at.isAfter(from) || at.isAfter(until)) continue;
      if (settings.notifications.isOn(ReminderKind.dailyPlanning)) {
        yield PlannedReminder(
          key: 'prompt:daily:$day',
          kind: ReminderKind.dailyPlanning,
          at: at,
          title: 'Plan your day',
          body: "Take a minute to look at today's tasks and schedule.",
        );
      }
      if (settings.notifications.isOn(ReminderKind.weeklyPlanning) &&
          day.weekday == settings.weekStart.weekday) {
        yield PlannedReminder(
          key: 'prompt:weekly:$day',
          kind: ReminderKind.weeklyPlanning,
          at: at,
          title: 'Plan your week',
          body: 'Set your top priorities for the week ahead.',
        );
      }
    }
  }

  /// Open tasks whose due time is before [now], most overdue first.
  List<OverdueTask> overdue(Iterable<TaskRecord> tasks, DateTime now) {
    final at = tz.TZDateTime.from(now, _zone);
    final out = <OverdueTask>[];
    for (final t in tasks) {
      final day = t.dueDate;
      if (t.deleted || !t.status.isOpen || day == null) continue;
      final time = _minutes(t.dueTime);
      // A task with no time is overdue once its day is over.
      final due = time == null ? _localAt(day.addDays(1), 0) : _localAt(day, time ~/ 60, time % 60);
      if (due.isBefore(at)) out.add(OverdueTask(t, due));
    }
    return out..sort((a, b) => a.due.compareTo(b.due));
  }

  /// Maintenance items whose due day is before [now]'s day, most overdue
  /// first.
  List<MaintenanceItemRecord> overdueMaintenance(
    Iterable<MaintenanceItemRecord> items,
    DateTime now,
  ) {
    final at = tz.TZDateTime.from(now, _zone);
    final today = LocalDate(at.year, at.month, at.day);
    return [
      for (final i in items)
        if (!i.deleted && i.nextDue != null && i.nextDue!.isBefore(today)) i,
    ]..sort((a, b) {
      final byDue = a.nextDue!.compareTo(b.nextDue!);
      return byDue != 0 ? byDue : a.name.compareTo(b.name);
    });
  }

  /// Inventory items whose warranty ends in the next
  /// [warrantyNoticeDays] days, soonest first; none while the inventory is
  /// turned off.
  List<InventoryItemRecord> warrantiesEnding(Iterable<InventoryItemRecord> items, DateTime now) {
    if (!settings.showInventory) return const [];
    final at = tz.TZDateTime.from(now, _zone);
    return warrantiesEndingSoon(items, LocalDate(at.year, at.month, at.day));
  }

  static int? _minutes(String? hhmm) {
    final m = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(hhmm ?? '');
    return m == null ? null : int.parse(m[1]!) * 60 + int.parse(m[2]!);
  }

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// "4:05 PM".
  static String clock(tz.TZDateTime t) {
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$hour:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  /// "Today at 4:00 PM", "Tomorrow, all day", "Due Fri at 9:30 AM".
  static String describe(
    OccurrenceKind kind,
    tz.TZDateTime at, {
    required bool allDay,
    required tz.TZDateTime now,
  }) {
    final day = LocalDate(at.year, at.month, at.day);
    final today = LocalDate(now.year, now.month, now.day);
    final dayName = day == today
        ? 'Today'
        : day == today.addDays(1)
        ? 'Tomorrow'
        : day.isBefore(today.addDays(7))
        ? _weekdays[day.weekday - 1]
        : EditorDates.short(day);
    if (kind == OccurrenceKind.task) {
      final name = day == today || day == today.addDays(1) ? dayName.toLowerCase() : dayName;
      return allDay ? 'Due $name' : 'Due $name at ${clock(at)}';
    }
    return allDay ? '$dayName, all day' : '$dayName at ${clock(at)}';
  }
}

/// Short dates for reminder text.
abstract final class EditorDates {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "Dec 24".
  static String short(LocalDate d) => '${_months[d.month - 1]} ${d.day}';
}
