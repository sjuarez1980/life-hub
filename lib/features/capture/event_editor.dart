import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/capture/domain/repeat_choice.dart';
import 'package:life_hub/features/capture/widgets/edit_scope_dialog.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/family/widgets/person_picker.dart';
import 'package:life_hub/features/settings/calendar_settings_card.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the event editor: for a new event when [event] is null (starting
/// from [title] and [date], if given), or for [event]. For a repeating
/// event, [occurrenceDate] is the occurrence being edited; saving asks
/// which occurrences the change applies to. Returns the event's id once
/// saved, or null if closed without saving.
Future<String?> showEventEditor(
  BuildContext context, {
  EventRecord? event,
  LocalDate? occurrenceDate,
  String? title,
  LocalDate? date,
  String? personId,
  EventType? type,
}) => showAdaptiveEditor<String>(
  context,
  builder: (_) => EventEditor(
    event: event,
    occurrenceDate: occurrenceDate,
    initialTitle: title,
    initialDate: date,
    initialPersonId: personId,
    initialType: type,
  ),
);

/// Reminder choices for events: minutes before the start.
const eventReminderChoices = {
  0: 'At the start',
  10: '10 min',
  30: '30 min',
  60: '1 hour',
  1440: '1 day',
};

/// Every event field from Step 1.2. (People and links to appointments,
/// bills, meals, workouts and memories get pickers once those sections
/// exist; for now an event can be linked to a task.)
class EventEditor extends ConsumerStatefulWidget {
  const EventEditor({
    this.event,
    this.occurrenceDate,
    this.initialTitle,
    this.initialDate,
    this.initialPersonId,
    this.initialType,
    super.key,
  });

  final EventRecord? event;
  final LocalDate? occurrenceDate;
  final String? initialTitle;
  final LocalDate? initialDate;

  /// Who a new event is for (a family member's id).
  final String? initialPersonId;

  /// A new event's type (the Family page's important dates are School).
  final EventType? initialType;

  static const newTitle = 'New event';
  static const editTitle = 'Edit event';
  static const titleRequired = 'Give the event a title.';
  static const needsStartTime = 'Choose a start time, or make it all day.';
  static const endsBeforeStart = 'The event ends before it starts.';
  static const deleteTitle = 'Delete this event?';
  static const typeLabel = 'Type';
  static const typeHelp = 'Sorts it on the Family Calendar.';
  static const fromSeason =
      'Part of an activity season. Changing the season on the profile '
      'resets its times; single-day changes stay.';
  static const deleteMessage =
      'It will be removed from your calendar on every device.';

  @override
  ConsumerState<EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends ConsumerState<EventEditor> {
  late final TextEditingController _title;
  late final TextEditingController _location;
  late final TextEditingController _notes;
  late bool _allDay;
  late LocalDate _start;
  late LocalDate? _end;
  late String? _startTime;
  late String? _endTime;
  late String? _zone;
  late String? _category;
  late RepeatChoice _repeat;
  late Set<int> _reminders;
  late String? _linkedTask;
  late String? _person;
  late EventType? _type;

  // The values the editor opened with, to tell what changed.
  late final Map<String, Object?> _initial;

  String? _titleError;
  String? _timeError;
  bool _saving = false;

  bool get _repeating => widget.event?.recurrence?.trim().isNotEmpty ?? false;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    final today = ref.read(todayProvider);
    _title = TextEditingController(text: e?.title ?? widget.initialTitle ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    // An occurrence of a repeating event shows that occurrence's dates.
    final start =
        widget.occurrenceDate ?? e?.startDate ?? widget.initialDate ?? today;
    final span = e?.endDate
        ?.toUtcMidnight()
        .difference(e.startDate.toUtcMidnight())
        .inDays;
    _start = start;
    _end = span == null ? null : start.addDays(span);
    _allDay = e == null || e.allDay || e.startTime == null;
    _startTime = e?.startTime;
    _endTime = e?.endTime;
    _zone = e?.timeZone;
    _category = e?.category;
    _repeat = RepeatChoice.fromRule(e?.recurrence, e?.startDate ?? start);
    // A new event starts with the default reminders from Settings.
    _reminders = e == null
        ? {...?ref.read(plannerSettingsProvider).value?.defaultReminderMinutes}
        : {...e.reminderMinutes};
    _linkedTask = e?.linkedType == LinkedType.task ? e?.linkedId : null;
    _person = e == null ? widget.initialPersonId : e.personId;
    _type = e == null ? widget.initialType : e.eventType;
    _initial = _snapshot();
    for (final c in [_title, _location, _notes]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  Map<String, Object?> _snapshot() => {
    'title': _title.text,
    'location': _location.text,
    'notes': _notes.text,
    'allDay': _allDay,
    'start': _start,
    'end': _end,
    'startTime': _startTime,
    'endTime': _endTime,
    'zone': _zone,
    'category': _category,
    'repeat': _repeat,
    'reminders': (_reminders.toList()..sort()).join(','),
    'linkedTask': _linkedTask,
    'person': _person,
    'type': _type,
  };

  bool _changed(String key) => _snapshot()[key] != _initial[key];

  bool get _dirty => _initial.keys.any(_changed);

  static int _minutes(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  bool _validate() {
    final title = _title.text.trim();
    String? timeError;
    final end = _end;
    if (end != null && end.isBefore(_start)) {
      timeError = EventEditor.endsBeforeStart;
    } else if (!_allDay) {
      if (_startTime == null) {
        timeError = EventEditor.needsStartTime;
      } else if (_endTime != null &&
          (end == null || end == _start) &&
          _minutes(_endTime!) <= _minutes(_startTime!)) {
        timeError = EventEditor.endsBeforeStart;
      }
    }
    setState(() {
      _titleError = title.isEmpty ? EventEditor.titleRequired : null;
      _timeError = timeError;
    });
    return _titleError == null && _timeError == null;
  }

  /// Every field, for a new event or a change to a single event.
  CalendarEventsCompanion _all(String? defaultZone) => CalendarEventsCompanion(
    title: Value(_title.text.trim()),
    startDate: Value(_start),
    endDate: Value(_end),
    allDay: Value(_allDay),
    startTime: Value(_allDay ? null : _startTime),
    endTime: Value(_allDay ? null : _endTime),
    timeZone: Value(_allDay ? null : (_zone ?? defaultZone)),
    location: Value(_blank(_location.text)),
    notes: Value(_blank(_notes.text)),
    category: Value(_category),
    recurrence: Value(_repeat.toRule(_start)),
    reminderMinutes: Value(_reminders.toList()..sort()),
    linkedType: Value(_linkedTask == null ? null : LinkedType.task),
    linkedId: Value(_linkedTask),
    personId: Value(_person),
    eventType: Value(_type),
  );

  /// Only the fields that changed (so a change to one occurrence or the
  /// rest of a series leaves everything else as it is).
  CalendarEventsCompanion _changes(String? defaultZone) {
    final all = _all(defaultZone);
    final timesChanged =
        _changed('allDay') || _changed('startTime') || _changed('endTime');
    return CalendarEventsCompanion(
      title: _changed('title') ? all.title : const Value.absent(),
      startDate: _changed('start') ? all.startDate : const Value.absent(),
      endDate: _changed('end') ? all.endDate : const Value.absent(),
      allDay: timesChanged ? all.allDay : const Value.absent(),
      startTime: timesChanged ? all.startTime : const Value.absent(),
      endTime: timesChanged ? all.endTime : const Value.absent(),
      timeZone: timesChanged || _changed('zone')
          ? all.timeZone
          : const Value.absent(),
      location: _changed('location') ? all.location : const Value.absent(),
      notes: _changed('notes') ? all.notes : const Value.absent(),
      category: _changed('category') ? all.category : const Value.absent(),
      recurrence: _changed('repeat') ? all.recurrence : const Value.absent(),
      reminderMinutes: _changed('reminders')
          ? all.reminderMinutes
          : const Value.absent(),
      linkedType: _changed('linkedTask')
          ? all.linkedType
          : const Value.absent(),
      linkedId: _changed('linkedTask') ? all.linkedId : const Value.absent(),
      personId: _changed('person') ? all.personId : const Value.absent(),
      eventType: _changed('type') ? all.eventType : const Value.absent(),
    );
  }

  Future<void> _save() async {
    if (!_validate()) return;
    final repo = ref.read(eventRepositoryProvider);
    final settings = await ref.read(userSettingsRepositoryProvider).read();
    final existing = widget.event;
    if (!mounted) return;
    if (existing == null) {
      setState(() => _saving = true);
      final id = await repo.add(
        _all(settings.timeZone),
        defaultZone: settings.timeZone,
      );
      if (mounted) Navigator.of(context).pop(id);
      return;
    }
    if (!_dirty) {
      Navigator.of(context).pop(existing.id);
      return;
    }
    var scope = EditScope.all;
    if (_repeating) {
      final picked = await askEditScope(context, action: 'Change');
      if (picked == null) return;
      scope = picked;
    }
    setState(() => _saving = true);
    try {
      await repo.editOccurrence(
        existing,
        widget.occurrenceDate ?? existing.startDate,
        _changes(settings.timeZone),
        scope,
      );
      if (mounted) Navigator.of(context).pop(existing.id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final existing = widget.event!;
    final EditScope scope;
    if (_repeating) {
      final picked = await askEditScope(context, action: 'Delete');
      if (picked == null) return;
      scope = picked;
    } else {
      final yes = await confirmDelete(
        context,
        title: EventEditor.deleteTitle,
        message: EventEditor.deleteMessage,
      );
      if (!yes) return;
      scope = EditScope.all;
    }
    if (!mounted) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(eventRepositoryProvider)
          .deleteOccurrence(
            existing,
            widget.occurrenceDate ?? existing.startDate,
            scope,
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(plannerSettingsProvider).value;
    final tasks = ref.watch(allTasksProvider).value ?? const <TaskRecord>[];
    final zone = _zone ?? settings?.timeZone ?? TimeZones.defaultZone;
    return EditorFrame(
      title: widget.event == null
          ? EventEditor.newTitle
          : EventEditor.editTitle,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      onDelete: widget.event == null ? null : _delete,
      children: [
        TextField(
          controller: _title,
          autofocus: widget.event == null,
          maxLength: 500,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Title',
            errorText: _titleError,
          ),
          onSubmitted: (_) => _save(),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.wb_sunny_outlined),
          title: const Text('All day'),
          value: _allDay,
          onChanged: (on) => setState(() {
            _allDay = on;
            _timeError = null;
          }),
        ),
        DateField(
          label: 'Starts',
          value: _start,
          clearable: false,
          onChanged: (d) => setState(() {
            if (d == null) return;
            // Moving the start keeps the length.
            final end = _end;
            if (end != null) {
              _end = d.addDays(
                end.toUtcMidnight().difference(_start.toUtcMidnight()).inDays,
              );
            }
            _start = d;
            _timeError = null;
          }),
        ),
        if (!_allDay)
          TimeField(
            label: 'Start time',
            value: _startTime,
            onChanged: (t) => setState(() {
              _startTime = t;
              _timeError = null;
            }),
          ),
        DateField(
          label: 'Ends',
          value: _end,
          onChanged: (d) => setState(() {
            _end = d;
            _timeError = null;
          }),
        ),
        if (!_allDay)
          TimeField(
            label: 'End time',
            value: _endTime,
            onChanged: (t) => setState(() {
              _endTime = t;
              _timeError = null;
            }),
          ),
        if (_timeError != null)
          Text(
            _timeError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (!_allDay)
          PickerRow(
            icon: Icons.public,
            label: 'Time zone',
            value: zone.replaceAll('_', ' '),
            onTap: () async {
              final picked = await showDialog<String>(
                context: context,
                builder: (_) => TimeZonePickerDialog(current: zone),
              );
              if (picked != null) setState(() => _zone = picked);
            },
          ),
        RepeatField(
          value: _repeat,
          start: _start,
          onChanged: (r) => setState(() => _repeat = r),
        ),
        const FieldLabel('Reminders'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final MapEntry(:key, :value) in eventReminderChoices.entries)
              FilterChip(
                label: Text(value),
                selected: _reminders.contains(key),
                onSelected: (on) => setState(() {
                  _reminders = {..._reminders};
                  on ? _reminders.add(key) : _reminders.remove(key);
                }),
              ),
          ],
        ),
        CategoryPicker(
          value: _category,
          onChanged: (c) => setState(() => _category = c),
        ),
        PersonPicker(
          value: _person,
          onChanged: (p) => setState(() => _person = p),
        ),
        DropdownButtonFormField<EventType?>(
          initialValue: _type,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: EventEditor.typeLabel,
            helperText: EventEditor.typeHelp,
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('None')),
            for (final t in EventType.values)
              DropdownMenuItem(value: t, child: Text(t.label)),
          ],
          onChanged: (t) => setState(() => _type = t),
        ),
        if (widget.event?.linkedType == LinkedType.activity)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              EventEditor.fromSeason,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        const FieldLabel('Details'),
        TextField(
          controller: _location,
          maxLength: 500,
          decoration: const InputDecoration(labelText: 'Location'),
        ),
        DropdownButtonFormField<String?>(
          initialValue: tasks.any((t) => t.id == _linkedTask)
              ? _linkedTask
              : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Linked task'),
          items: [
            const DropdownMenuItem(value: null, child: Text('None')),
            for (final task in tasks)
              DropdownMenuItem(
                value: task.id,
                child: Text(task.title, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() => _linkedTask = id),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _notes,
          minLines: 3,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Notes',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  static String? _blank(String text) =>
      text.trim().isEmpty ? null : text.trim();
}
