import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/family/data/activity_repository.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the season editor for [personId]: a new season when [activity]
/// is null. Returns the season's id once saved.
Future<String?> showActivityEditor(
  BuildContext context, {
  required String personId,
  ActivityRecord? activity,
}) => showAdaptiveEditor<String>(
  context,
  builder: (_) => ActivityEditor(personId: personId, activity: activity),
);

/// One season of an activity: name, dates, weekly times (each becomes a
/// repeating event), place, coach, packing list and notes.
class ActivityEditor extends ConsumerStatefulWidget {
  const ActivityEditor({required this.personId, this.activity, super.key});

  final String personId;
  final ActivityRecord? activity;

  static const newTitle = 'New activity season';
  static const editTitle = 'Edit season';
  static const nameRequired = 'Give the activity a name.';
  static const endsBeforeStart = 'The season ends before it starts.';
  static const needsDay = 'Pick at least one day for each time.';
  static const addTime = 'Add a weekly time';
  static const scheduleHelp =
      'Each time becomes a repeating event on the calendar for the season.';
  static const deleteTitle = 'Delete this season?';
  static const deleteMessage =
      'Its events come off the calendar on every device.';
  static const noList = 'No list';

  @override
  ConsumerState<ActivityEditor> createState() => _ActivityEditorState();
}

class _ActivityEditorState extends ConsumerState<ActivityEditor> {
  late final TextEditingController _name;
  late final TextEditingController _location;
  late final TextEditingController _notes;
  late final TextEditingController _coachName;
  late final TextEditingController _coachRole;
  late final TextEditingController _coachPhone;
  late LocalDate _start;
  late LocalDate _end;
  late List<ScheduleSlot> _slots;
  late String? _category;
  late Set<int> _reminders;
  late String? _packingList;
  late final String _initial;

  String? _nameError;
  String? _dateError;
  String? _slotError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final a = widget.activity;
    final today = ref.read(todayProvider);
    _name = TextEditingController(text: a?.name ?? '');
    _location = TextEditingController(text: a?.location ?? '');
    _notes = TextEditingController(text: a?.notes ?? '');
    _coachName = TextEditingController(text: a?.coach?.name ?? '');
    _coachRole = TextEditingController(text: a?.coach?.role ?? '');
    _coachPhone = TextEditingController(text: a?.coach?.phone ?? '');
    _start = a?.seasonStart ?? today;
    _end = a?.seasonEnd ?? today.addDays(90);
    _slots = [...?a?.schedule];
    _category = a?.category;
    _reminders = {...?a?.reminderMinutes};
    _packingList = a?.packingListId;
    _initial = _snapshot();
    for (final c in _controllers) {
      c.addListener(() => setState(() {}));
    }
  }

  List<TextEditingController> get _controllers => [
    _name,
    _location,
    _notes,
    _coachName,
    _coachRole,
    _coachPhone,
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  String _snapshot() => [
    for (final c in _controllers) c.text.trim(),
    _start,
    _end,
    jsonEncode([for (final s in _slots) s.toJson()]),
    _category,
    (_reminders.toList()..sort()).join(','),
    _packingList,
  ].join('|');

  bool get _dirty => _snapshot() != _initial;

  static String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  void _setSlot(ScheduleSlot slot) => setState(() {
    _slots = [for (final s in _slots) s.id == slot.id ? slot : s];
    _slotError = null;
  });

  bool _validate() {
    setState(() {
      _nameError = _name.text.trim().isEmpty
          ? ActivityEditor.nameRequired
          : null;
      _dateError = _end.isBefore(_start) ? ActivityEditor.endsBeforeStart : null;
      _slotError = _slots.any((s) => s.days.isEmpty)
          ? ActivityEditor.needsDay
          : null;
    });
    return _nameError == null && _dateError == null && _slotError == null;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    final repo = ref.read(activityRepositoryProvider);
    final settings = await ref.read(userSettingsRepositoryProvider).read();
    final coachName = _coachName.text.trim();
    final values = ActivitiesCompanion(
      personId: Value(widget.personId),
      name: Value(_name.text.trim()),
      seasonStart: Value(_start),
      seasonEnd: Value(_end),
      schedule: Value(_slots),
      location: Value(_text(_location)),
      notes: Value(_text(_notes)),
      coach: Value(
        coachName.isEmpty
            ? null
            : FamilyContact(
                name: coachName,
                role: _coachRole.text.trim(),
                phone: _coachPhone.text.trim(),
              ),
      ),
      category: Value(_category),
      reminderMinutes: Value(_reminders.toList()..sort()),
      packingListId: Value(_packingList),
    );
    if (!mounted) return;
    setState(() => _saving = true);
    try {
      final existing = widget.activity;
      final String id;
      if (existing == null) {
        id = await repo.add(values, timeZone: settings.timeZone);
      } else {
        id = existing.id;
        await repo.edit(id, values, timeZone: settings.timeZone);
      }
      if (mounted) Navigator.of(context).pop(id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final yes = await confirmDelete(
      context,
      title: ActivityEditor.deleteTitle,
      message: ActivityEditor.deleteMessage,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(activityRepositoryProvider).delete(widget.activity!.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lists = ref.watch(listsProvider).value ?? const <ListRecord>[];
    final choosable = [
      for (final l in lists)
        if (!l.archived && !l.isTemplate) l,
    ];
    final error = Theme.of(context).colorScheme.error;
    return EditorFrame(
      title: widget.activity == null
          ? ActivityEditor.newTitle
          : ActivityEditor.editTitle,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      onDelete: widget.activity == null ? null : _delete,
      children: [
        TextField(
          controller: _name,
          autofocus: widget.activity == null,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Activity',
            hintText: 'Baseball, Dance, Piano',
            errorText: _nameError,
            counterText: '',
          ),
        ),
        DateField(
          label: 'Season starts',
          value: _start,
          clearable: false,
          onChanged: (d) => setState(() {
            if (d != null) _start = d;
            _dateError = null;
          }),
        ),
        DateField(
          label: 'Season ends',
          value: _end,
          clearable: false,
          errorText: _dateError,
          onChanged: (d) => setState(() {
            if (d != null) _end = d;
            _dateError = null;
          }),
        ),
        const FieldLabel('Weekly schedule'),
        Text(
          ActivityEditor.scheduleHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        for (final slot in _slots)
          _SlotCard(
            key: ValueKey(slot.id),
            slot: slot,
            onChanged: _setSlot,
            onRemove: () => setState(
              () => _slots = [
                for (final s in _slots)
                  if (s.id != slot.id) s,
              ],
            ),
          ),
        if (_slotError != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(_slotError!, style: TextStyle(color: error)),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(
              () => _slots = [
                ..._slots,
                ScheduleSlot(
                  id: ActivityRepository.newSlotId(),
                  kind: SlotKind.practice,
                  days: const [],
                ),
              ],
            ),
            icon: const Icon(Icons.add),
            label: const Text(ActivityEditor.addTime),
          ),
        ),
        TextField(
          controller: _location,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Location',
            hintText: 'Where it usually is',
            counterText: '',
          ),
        ),
        CategoryPicker(
          value: _category,
          onChanged: (c) => setState(() => _category = c),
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
        const FieldLabel('Coach'),
        TextField(
          controller: _coachName,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Coach name',
            counterText: '',
          ),
        ),
        TextField(
          controller: _coachRole,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: 'Role',
            hintText: 'Head coach, Teacher',
            counterText: '',
          ),
        ),
        TextField(
          controller: _coachPhone,
          maxLength: 40,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Coach phone',
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String?>(
          initialValue: choosable.any((l) => l.id == _packingList)
              ? _packingList
              : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Packing list'),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text(ActivityEditor.noList),
            ),
            for (final l in choosable)
              DropdownMenuItem(
                value: l.id,
                child: Text(l.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() => _packingList = id),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _notes,
          minLines: 2,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Notes',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}

/// One weekly time: kind, days, start and end, place.
class _SlotCard extends StatefulWidget {
  const _SlotCard({
    required this.slot,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final ScheduleSlot slot;
  final ValueChanged<ScheduleSlot> onChanged;
  final VoidCallback onRemove;

  static const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  State<_SlotCard> createState() => _SlotCardState();
}

class _SlotCardState extends State<_SlotCard> {
  late final _location = TextEditingController(text: widget.slot.location);

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    return Card(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<SlotKind>(
                    initialValue: slot.kind,
                    decoration: const InputDecoration(labelText: 'What'),
                    items: [
                      for (final k in SlotKind.values)
                        DropdownMenuItem(value: k, child: Text(k.label)),
                    ],
                    onChanged: (k) =>
                        widget.onChanged(slot.copyWith(kind: k ?? slot.kind)),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove this time',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var d = 1; d <= 7; d++)
                  Semantics(
                    label: _SlotCard.dayNames[d - 1],
                    excludeSemantics: true,
                    selected: slot.days.contains(d),
                    button: true,
                    child: FilterChip(
                      label: Text(_SlotCard.days[d - 1]),
                      tooltip: _SlotCard.dayNames[d - 1],
                      showCheckmark: false,
                      selected: slot.days.contains(d),
                      onSelected: (on) {
                        final days = {...slot.days};
                        on ? days.add(d) : days.remove(d);
                        widget.onChanged(
                          slot.copyWith(days: days.toList()..sort()),
                        );
                      },
                    ),
                  ),
              ],
            ),
            TimeField(
              label: 'Starts',
              value: slot.startTime,
              onChanged: (t) => widget.onChanged(
                slot.copyWith(
                  startTime: () => t,
                  endTime: t == null ? () => null : null,
                ),
              ),
            ),
            TimeField(
              label: 'Ends',
              value: slot.endTime,
              enabled: slot.startTime != null,
              onChanged: (t) =>
                  widget.onChanged(slot.copyWith(endTime: () => t)),
            ),
            TextField(
              controller: _location,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Location for this time',
                hintText: 'If not the usual place',
                counterText: '',
              ),
              onChanged: (text) =>
                  widget.onChanged(slot.copyWith(location: text)),
            ),
          ],
        ),
      ),
    );
  }
}
