import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/shell/sync_status_indicator.dart';
import 'package:life_hub/app/sync_scope.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// How an event made on the debug screen repeats.
enum DebugEventRepeat {
  never('Never', null),
  daily('Daily', 'RRULE:FREQ=DAILY'),
  weekly('Weekly', 'RRULE:FREQ=WEEKLY'),
  weeklyFive('Weekly, 5 times', 'RRULE:FREQ=WEEKLY;COUNT=5');

  const DebugEventRepeat(this.label, this.rule);

  final String label;
  final String? rule;
}

/// Asks which occurrences of a repeating event a change applies to.
Future<EditScope?> askEditScope(BuildContext context, {required String action}) =>
    showDialog<EditScope>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('$action a repeating event'),
        children: [
          for (final scope in EditScope.values)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(scope),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Text(scope.label),
              ),
            ),
        ],
      ),
    );

/// Debug only: the calendar data layer through its providers. A week of
/// occurrences (events, dated tasks, holidays), conflicts, and adding,
/// renaming and deleting events, with the "this one / following / all"
/// choice for repeating ones.
class CalendarDebugScreen extends ConsumerStatefulWidget {
  const CalendarDebugScreen({super.key});

  static const title = 'Calendar (debug)';
  static const nothingThisWeek = 'Nothing on the calendar this week.';

  @override
  ConsumerState<CalendarDebugScreen> createState() => _CalendarDebugScreenState();
}

class _CalendarDebugScreenState extends ConsumerState<CalendarDebugScreen> {
  final _title = TextEditingController();
  final _time = TextEditingController();
  int _weekOffset = 0;
  DebugEventRepeat _repeat = DebugEventRepeat.never;
  bool _twoDays = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _time.dispose();
    super.dispose();
  }

  LocalDate get _monday {
    final today = ref.read(todayProvider);
    return today.addDays(1 - today.weekday + 7 * _weekOffset);
  }

  Future<void> _add() async {
    final title = _title.text.trim();
    final time = _time.text.trim();
    if (title.isEmpty) return;
    if (time.isNotEmpty && !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time)) {
      setState(() => _error = 'Use a time such as 09:30, or leave it empty for all day.');
      return;
    }
    final day = ref.read(todayProvider);
    final settings = await ref.read(userSettingsRepositoryProvider).read();
    await ref
        .read(eventRepositoryProvider)
        .add(
          CalendarEventsCompanion(
            title: Value(title),
            startDate: Value(day),
            endDate: Value(_twoDays ? day.addDays(1) : null),
            allDay: Value(time.isEmpty),
            startTime: Value(time.isEmpty ? null : time),
            recurrence: Value(_repeat.rule),
          ),
          defaultZone: settings.timeZone,
        );
    _title.clear();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final sync = SyncScope.of(context);
    final monday = _monday;
    final range = (from: monday, to: monday.addDays(6));
    final settings = ref.watch(plannerSettingsProvider).value ?? const PlannerSettings();
    final occurrences = ref.watch(occurrencesProvider(range)).value ?? const <Occurrence>[];
    final conflicts = ref.watch(conflictsProvider(range));
    return Material(
      child: SubPage(
        title: CalendarDebugScreen.title,
        onBack: () => context.canPop() ? context.pop() : context.go('/settings'),
        children: [
          Row(
            children: [
              const SyncStatusIndicator(),
              const Spacer(),
              TextButton.icon(
                onPressed: () => sync.syncNow(retryFailed: true),
                icon: const Icon(Icons.sync),
                label: const Text('Sync now'),
              ),
            ],
          ),
          Text(
            'Time zone: ${settings.timeZone} · US holidays '
            '${settings.showUsHolidays ? 'on' : 'off'} (change in Settings)',
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'New event title (today)'),
            maxLength: 500,
            onSubmitted: (_) => _add(),
          ),
          TextField(
            controller: _time,
            decoration: InputDecoration(
              labelText: 'Start time, HH:MM (empty = all day)',
              errorText: _error,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownButton<DebugEventRepeat>(
                value: _repeat,
                onChanged: (value) => setState(() => _repeat = value ?? _repeat),
                items: [
                  for (final repeat in DebugEventRepeat.values)
                    DropdownMenuItem(value: repeat, child: Text('Repeats: ${repeat.label}')),
                ],
              ),
              FilterChip(
                label: const Text('Two days'),
                selected: _twoDays,
                onSelected: (value) => setState(() => _twoDays = value),
              ),
              FilledButton(onPressed: _add, child: const Text('Add event')),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous week',
                onPressed: () => setState(() => _weekOffset--),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  'Week of $monday',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Next week',
                onPressed: () => setState(() => _weekOffset++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          if (occurrences.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(CalendarDebugScreen.nothingThisWeek, textAlign: TextAlign.center),
            ),
          for (var i = 0; i < 7; i++)
            _Day(
              day: monday.addDays(i),
              occurrences: OccurrenceService.onDay(occurrences, monday.addDays(i)),
              conflicts: [
                for (final c in conflicts)
                  if (c.day == monday.addDays(i)) c,
              ],
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.occurrences, required this.conflicts});

  final LocalDate day;
  final List<Occurrence> occurrences;
  final List<Conflict> conflicts;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    if (occurrences.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${_weekdays[day.weekday - 1]} $day', style: Theme.of(context).textTheme.titleSmall),
          for (final c in conflicts)
            Text(
              'Conflict: ${c.first.title} overlaps ${c.second.title}',
              style: TextStyle(color: colors.error),
            ),
          for (final o in occurrences) _OccurrenceTile(occurrence: o, day: day),
        ],
      ),
    );
  }
}

class _OccurrenceTile extends ConsumerWidget {
  const _OccurrenceTile({required this.occurrence, required this.day});

  final Occurrence occurrence;
  final LocalDate day;

  static String _hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _rename(BuildContext context, WidgetRef ref, EventRecord event) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: occurrence.title),
    );
    if (title == null || title.isEmpty || !context.mounted) return;
    final scope = occurrence.repeating
        ? await askEditScope(context, action: 'Change')
        : EditScope.all;
    if (scope == null) return;
    await ref
        .read(eventRepositoryProvider)
        .editOccurrence(
          event,
          occurrence.occurrenceDate,
          CalendarEventsCompanion(title: Value(title)),
          scope,
        );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, EventRecord event) async {
    final scope = occurrence.repeating
        ? await askEditScope(context, action: 'Delete')
        : EditScope.all;
    if (scope == null) return;
    await ref
        .read(eventRepositoryProvider)
        .deleteOccurrence(event, occurrence.occurrenceDate, scope);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = PlannerColors.of(context).mutedText;
    final event = occurrence.event;
    final when = occurrence.allDay
        ? (occurrence.firstDay == occurrence.lastDay
              ? 'all day'
              : 'all day, ${occurrence.firstDay} to ${occurrence.lastDay}')
        : '${_hhmm(occurrence.start!)}–${_hhmm(occurrence.end!)}';
    final details = [
      occurrence.kind.name,
      when,
      if (occurrence.repeating) 'repeats',
      if (event?.seriesId != null) 'changed occurrence',
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(switch (occurrence.kind) {
        OccurrenceKind.event => Icons.event,
        OccurrenceKind.task => Icons.check_box_outlined,
        OccurrenceKind.holiday => Icons.celebration_outlined,
      }),
      title: Text(occurrence.title),
      subtitle: Text(details, style: TextStyle(color: muted)),
      trailing: event == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Rename ${occurrence.title} on $day',
                  onPressed: () => _rename(context, ref, event),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete ${occurrence.title} on $day',
                  onPressed: () => _delete(context, ref, event),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
    );
  }
}

/// Asks for a new title. Owns its text controller, so the controller lives
/// as long as the dialog (including its closing animation).
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Rename event'),
    content: TextField(controller: _controller, autofocus: true),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
        child: const Text('Save'),
      ),
    ],
  );
}
