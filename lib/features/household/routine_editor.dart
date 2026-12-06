import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/family/widgets/person_picker.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the routine editor: a new routine when [routine] is null. Returns
/// the routine's id once saved, or null when closed or deleted.
Future<String?> showRoutineEditor(BuildContext context, {RoutineRecord? routine}) =>
    showAdaptiveEditor<String>(context, builder: (_) => RoutineEditor(routine: routine));

/// A routine's name, room, how often, who it is for, and notes.
class RoutineEditor extends ConsumerStatefulWidget {
  const RoutineEditor({this.routine, super.key});

  final RoutineRecord? routine;

  static const newTitle = 'New routine';
  static const editTitle = 'Edit routine';
  static const nameLabel = 'Routine';
  static const areaLabel = 'Room or area';
  static const frequencyLabel = 'How often';
  static const daysLabel = 'On';
  static const dayOfMonthLabel = 'Day of the month';
  static const seasonsLabel = 'Seasons';
  static const notesLabel = 'Notes';
  static const lastDay = 'Last day';
  static const nameRequired = 'Give the routine a name.';
  static const daysRequired = 'Pick at least one day.';
  static const deleteTitle = 'Delete this routine?';
  static const deleteMessage = 'Its history is deleted on every device.';
  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  ConsumerState<RoutineEditor> createState() => _RoutineEditorState();
}

class _RoutineEditorState extends ConsumerState<RoutineEditor> {
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _notes;
  late RoutineFrequency _frequency;
  late Set<int> _days;
  late int _dayOfMonth;
  late Set<Season> _seasons;
  late String? _person;
  String? _nameError;
  bool _saving = false;
  late final List<Object?> _initial;

  @override
  void initState() {
    super.initState();
    final r = widget.routine;
    _name = TextEditingController(text: r?.name ?? '');
    _area = TextEditingController(text: r?.area ?? '');
    _notes = TextEditingController(text: r?.notes ?? '');
    _frequency = r?.frequency ?? RoutineFrequency.daily;
    _days = {...?r?.days};
    _dayOfMonth = r?.dayOfMonth ?? 1;
    _seasons = r == null || r.seasons.isEmpty ? {} : seasonsOf(r);
    _person = r?.personId;
    _initial = _snapshot();
    for (final c in [_name, _area, _notes]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _notes.dispose();
    super.dispose();
  }

  List<Object?> _snapshot() => [
    _name.text.trim(),
    _area.text.trim(),
    _notes.text.trim(),
    _frequency,
    (_days.toList()..sort()).join(','),
    _dayOfMonth,
    [
      for (final s in Season.values)
        if (_seasons.contains(s)) s.wire,
    ].join(','),
    _person,
  ];

  bool get _dirty {
    final now = _snapshot();
    for (var i = 0; i < now.length; i++) {
      if (now[i] != _initial[i]) return true;
    }
    return false;
  }

  bool get _daysMissing => _frequency == RoutineFrequency.weekly && _days.isEmpty;

  String? _text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    setState(() => _nameError = _name.text.trim().isEmpty ? RoutineEditor.nameRequired : null);
    if (_nameError != null || _daysMissing) return;
    final values = RoutinesCompanion(
      name: Value(_name.text.trim()),
      area: Value(_text(_area)),
      notes: Value(_text(_notes)),
      frequency: Value(_frequency),
      days: Value(_days.toList()..sort()),
      dayOfMonth: Value(_dayOfMonth),
      seasons: Value([for (final s in _seasons) s.wire]),
      personId: Value(_person),
    );
    final repo = ref.read(routineRepositoryProvider);
    setState(() => _saving = true);
    try {
      final existing = widget.routine;
      final String id;
      if (existing == null) {
        id = await repo.add(values);
      } else {
        id = existing.id;
        await repo.edit(id, values);
      }
      if (mounted) Navigator.of(context).pop(id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final yes = await confirmDelete(
      context,
      title: RoutineEditor.deleteTitle,
      message: RoutineEditor.deleteMessage,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(routineRepositoryProvider).delete(widget.routine!.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    return EditorFrame(
      title: widget.routine == null ? RoutineEditor.newTitle : RoutineEditor.editTitle,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      onDelete: widget.routine == null ? null : _delete,
      children: [
        TextField(
          controller: _name,
          autofocus: widget.routine == null,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: RoutineEditor.nameLabel,
            hintText: 'Take out the trash',
            errorText: _nameError,
          ),
        ),
        TextField(
          controller: _area,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: RoutineEditor.areaLabel,
            hintText: 'Kitchen',
          ),
        ),
        const FieldLabel(RoutineEditor.frequencyLabel),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final f in RoutineFrequency.values)
              ChoiceChip(
                label: Text(f.label),
                selected: _frequency == f,
                onSelected: (_) => setState(() => _frequency = f),
              ),
          ],
        ),
        gap,
        if (_frequency == RoutineFrequency.weekly) ...[
          const FieldLabel(RoutineEditor.daysLabel),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  label: Text(RoutineEditor.weekdays[d - 1]),
                  selected: _days.contains(d),
                  onSelected: (on) => setState(() => on ? _days.add(d) : _days.remove(d)),
                ),
            ],
          ),
          if (_daysMissing)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                RoutineEditor.daysRequired,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          gap,
        ],
        if (_frequency == RoutineFrequency.monthly) ...[
          SizedBox(
            width: AppSizes.dialogMinWidth,
            child: DropdownButtonFormField<int>(
              initialValue: _dayOfMonth.clamp(1, 31),
              decoration: const InputDecoration(labelText: RoutineEditor.dayOfMonthLabel),
              items: [
                for (var d = 1; d <= 31; d++)
                  DropdownMenuItem(
                    value: d,
                    child: Text(d == 31 ? RoutineEditor.lastDay : ordinal(d)),
                  ),
              ],
              onChanged: (d) => setState(() => _dayOfMonth = d ?? _dayOfMonth),
            ),
          ),
          gap,
        ],
        if (_frequency == RoutineFrequency.seasonal) ...[
          const FieldLabel(RoutineEditor.seasonsLabel),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in Season.values)
                FilterChip(
                  label: Text(s.label),
                  selected: _seasons.contains(s),
                  onSelected: (on) => setState(() => on ? _seasons.add(s) : _seasons.remove(s)),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              'Once each season chosen (every season when none are). Spring is March to May.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          gap,
        ],
        PersonPicker(value: _person, onChanged: (p) => setState(() => _person = p)),
        gap,
        TextField(
          controller: _notes,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(labelText: RoutineEditor.notesLabel),
        ),
      ],
    );
  }
}
