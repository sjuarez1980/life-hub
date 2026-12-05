import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:timezone/timezone.dart' as tz;

/// How much of a day's work is done: "x of y tasks done".
typedef DaySnapshot = ({int done, int total});

/// The day's tasks, each once: everything due on the day plus everything
/// on its Today's Focus (which may be due another day). Archived tasks
/// don't count.
DaySnapshot daySnapshot({
  required List<TaskRecord> due,
  required List<TaskRecord> focus,
}) {
  final byId = <String, TaskRecord>{
    for (final t in [...due, ...focus])
      if (t.status != TaskStatus.archived) t.id: t,
  };
  return (
    done: byId.values.where((t) => t.status == TaskStatus.completed).length,
    total: byId.length,
  );
}

/// "3 of 5 tasks done" or "Nothing to do yet."
String daySnapshotText(DaySnapshot s) => s.total == 0
    ? 'Nothing to do yet.'
    : '${s.done} of ${s.total} ${s.total == 1 ? 'task' : 'tasks'} done';

/// The day's tasks sorted into the Daily page's sections, each task in one
/// section only.
class DaySections {
  const DaySections({
    required this.focus,
    required this.checklist,
    required this.calls,
    required this.errands,
  });

  /// Sorts [due] (due on the day) and [focus] (on the day's focus). Tasks
  /// in the Calls or Errands category go to those sections, along with
  /// [undatedCalls] and [undatedErrands] (open ones with no date, still to
  /// do some day). Focus wins over the other sections.
  factory DaySections.sort({
    required List<TaskRecord> due,
    required List<TaskRecord> focus,
    String? callsCategory,
    String? errandsCategory,
    List<TaskRecord> undatedCalls = const [],
    List<TaskRecord> undatedErrands = const [],
  }) {
    final focusIds = {for (final t in focus) t.id};
    final rest = [
      for (final t in due)
        if (!focusIds.contains(t.id)) t,
    ];
    bool inCategory(TaskRecord t, String? id) => id != null && t.category == id;
    List<TaskRecord> withUndated(
      List<TaskRecord> dated,
      List<TaskRecord> undated,
    ) => [
      ...dated,
      for (final t in undated)
        if (!focusIds.contains(t.id) && t.dueDate == null && t.status.isOpen) t,
    ];
    return DaySections(
      focus: focus,
      calls: withUndated([
        for (final t in rest)
          if (inCategory(t, callsCategory)) t,
      ], undatedCalls),
      errands: withUndated([
        for (final t in rest)
          if (inCategory(t, errandsCategory) && !inCategory(t, callsCategory))
            t,
      ], undatedErrands),
      checklist: [
        for (final t in rest)
          if (!inCategory(t, callsCategory) && !inCategory(t, errandsCategory))
            t,
      ],
    );
  }

  final List<TaskRecord> focus;
  final List<TaskRecord> checklist;
  final List<TaskRecord> calls;
  final List<TaskRecord> errands;
}

/// Something timed, placed on the day's schedule.
class ScheduleBlock {
  const ScheduleBlock({
    required this.occurrence,
    required this.start,
    required this.end,
    this.lane = 0,
    this.lanes = 1,
  });

  final Occurrence occurrence;

  /// Minutes from the day's midnight: 0 to 1440.
  final int start;
  final int end;

  /// Side-by-side position among blocks that overlap: lane [lane] of
  /// [lanes].
  final int lane;
  final int lanes;

  ScheduleBlock _inLane(int lane, int lanes) => ScheduleBlock(
    occurrence: occurrence,
    start: start,
    end: end,
    lane: lane,
    lanes: lanes,
  );

  @override
  String toString() => '${occurrence.title} $start–$end lane $lane/$lanes';
}

/// Lays out a day's timed events and tasks as time blocks.
abstract final class DaySchedule {
  /// Tasks snap to half hours when dropped into the schedule.
  static const slotMinutes = 30;

  /// How long a task with no estimate takes on the schedule.
  static const defaultTaskMinutes = 30;

  /// The shortest a block is drawn, so a five-minute event can be read.
  static const minBlockMinutes = 15;

  /// The timed items on [day] as blocks, ordered by start, with
  /// overlapping ones side by side. All-day items are left out.
  static List<ScheduleBlock> layout(
    List<Occurrence> occurrences,
    LocalDate day,
  ) {
    final blocks =
        <ScheduleBlock>[
          for (final o in occurrences)
            if (!o.allDay && o.coversDay(day) && o.start != null)
              _block(o, day),
        ]..sort((a, b) {
          final byStart = a.start.compareTo(b.start);
          return byStart != 0 ? byStart : b.end.compareTo(a.end);
        });
    return _lanes(blocks);
  }

  static ScheduleBlock _block(Occurrence o, LocalDate day) {
    final start = o.start!;
    final midnight = tz.TZDateTime(
      start.location,
      day.year,
      day.month,
      day.day,
    );
    int at(DateTime t) => t.difference(midnight).inMinutes.clamp(0, 24 * 60);
    final from = at(start);
    final task = o.task;
    final to = task != null
        ? from +
              (task.estimatedMinutes > 0
                  ? task.estimatedMinutes
                  : defaultTaskMinutes)
        : at(o.end ?? start);
    final shortest = from + minBlockMinutes;
    return ScheduleBlock(
      occurrence: o,
      start: from,
      end: (to < shortest ? shortest : to).clamp(0, 24 * 60),
    );
  }

  /// Gives each block a lane: blocks that overlap (directly or through a
  /// chain) form a group that shares its width out.
  static List<ScheduleBlock> _lanes(List<ScheduleBlock> sorted) {
    final out = <ScheduleBlock>[];
    var group = <(ScheduleBlock, int)>[];
    var laneEnds = <int>[];
    var groupEnd = -1;

    void close() {
      final lanes = laneEnds.length;
      out.addAll([for (final (b, lane) in group) b._inLane(lane, lanes)]);
      group = [];
      laneEnds = [];
      groupEnd = -1;
    }

    for (final b in sorted) {
      if (group.isNotEmpty && b.start >= groupEnd) close();
      var lane = laneEnds.indexWhere((end) => end <= b.start);
      if (lane == -1) {
        lane = laneEnds.length;
        laneEnds.add(b.end);
      } else {
        laneEnds[lane] = b.end;
      }
      group.add((b, lane));
      if (b.end > groupEnd) groupEnd = b.end;
    }
    if (group.isNotEmpty) close();
    return out;
  }

  /// "09:30" for 570 minutes.
  static String timeAt(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Minutes from midnight for "09:30", or null.
  static int? minutesOf(String? time) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(time ?? '');
    if (match == null) return null;
    return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
  }

  /// [minutes] rounded down to the slot it falls in.
  static int snap(int minutes) => minutes - minutes % slotMinutes;
}
