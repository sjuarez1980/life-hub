import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/domain/repeat_choice.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/family/widgets/person_picker.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the task editor: for a new task when [task] is null (starting
/// from [title] and [due], if given), or for [task]. Returns the task's id
/// once saved, or null if closed without saving.
Future<String?> showTaskEditor(
  BuildContext context, {
  TaskRecord? task,
  String? title,
  LocalDate? due,
  String? category,
  String? personId,
}) => showAdaptiveEditor<String>(
  context,
  builder: (_) => TaskEditor(
    task: task,
    initialTitle: title,
    initialDue: due,
    initialCategory: category,
    initialPersonId: personId,
  ),
);

/// Planner sections a task can belong to.
const taskSections = {
  'work': 'Work',
  'home': 'Home',
  'family': 'Family',
  'personal': 'Personal',
};

/// Reminder choices: minutes before the due time.
const reminderChoices = {
  0: 'At the time',
  5: '5 minutes before',
  15: '15 minutes before',
  30: '30 minutes before',
  60: '1 hour before',
  1440: '1 day before',
};

/// Every task field from Step 1.1 and the reminder from Step 1.3.
/// (Projects and people get pickers once those sections exist.)
class TaskEditor extends ConsumerStatefulWidget {
  const TaskEditor({
    this.task,
    this.initialTitle,
    this.initialDue,
    this.initialCategory,
    this.initialPersonId,
    super.key,
  });

  final TaskRecord? task;
  final String? initialTitle;
  final LocalDate? initialDue;

  /// A category id for a new task (such as Errands).
  final String? initialCategory;

  /// Who a new task is for (a family member's id).
  final String? initialPersonId;

  static const newTitle = 'New task';
  static const editTitle = 'Edit task';
  static const titleRequired = 'Give the task a title.';
  static const repeatNeedsDate = 'A repeating task needs a due date.';
  static const deleteTitle = 'Delete this task?';
  static const deleteMessage = 'It will be removed on every device.';
  static const deleteRepeatingMessage =
      'It repeats; deleting it removes every future repeat too, on every device.';

  @override
  ConsumerState<TaskEditor> createState() => _TaskEditorState();
}

/// The editor's values, compared to tell whether anything changed.
typedef _TaskValues = ({
  String title,
  String notes,
  LocalDate? due,
  String? time,
  TaskPriority priority,
  TaskStatus status,
  String? category,
  List<String> tags,
  RepeatChoice repeat,
  bool focus,
  String? section,
  String estimate,
  int? reminder,
  String? person,
});

class _TaskEditorState extends ConsumerState<TaskEditor> {
  late final _TaskValues _initial;
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late final TextEditingController _estimate;
  late LocalDate? _due;
  late String? _time;
  late TaskPriority _priority;
  late TaskStatus _status;
  late String? _category;
  late List<String> _tags;
  late RepeatChoice _repeat;
  late bool _focus;
  late String? _section;
  late int? _reminder;
  late String? _person;
  String? _titleError;
  String? _estimateError;
  String? _repeatError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    final today = ref.read(todayProvider);
    _title = TextEditingController(text: t?.title ?? widget.initialTitle ?? '');
    _notes = TextEditingController(text: t?.notes ?? '');
    _estimate = TextEditingController(
      text: (t?.estimatedMinutes ?? 0) == 0 ? '' : '${t!.estimatedMinutes}',
    );
    _due = t == null ? widget.initialDue : t.dueDate;
    _time = t?.dueTime;
    _priority = t?.priority ?? TaskPriority.none;
    _status = t?.status ?? TaskStatus.notStarted;
    _category = t == null ? widget.initialCategory : t.category;
    _tags = [...?t?.tags];
    _repeat = RepeatChoice.fromRule(t?.recurrence, t?.dueDate ?? today);
    _focus = t?.focusDate != null;
    _section = t?.section;
    // A new task starts with the first default reminder from Settings.
    _reminder = t == null
        ? ref
              .read(plannerSettingsProvider)
              .value
              ?.defaultReminderMinutes
              .where(reminderChoices.containsKey)
              .firstOrNull
        : t.reminderMinutes.isEmpty
        ? null
        : t.reminderMinutes.first;
    _person = t == null ? widget.initialPersonId : t.personId;
    _initial = _values;
    for (final c in [_title, _notes, _estimate]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _estimate.dispose();
    super.dispose();
  }

  _TaskValues get _values => (
    title: _title.text,
    notes: _notes.text,
    due: _due,
    time: _time,
    priority: _priority,
    status: _status,
    category: _category,
    tags: _tags,
    repeat: _repeat,
    focus: _focus,
    section: _section,
    estimate: _estimate.text,
    reminder: _reminder,
    person: _person,
  );

  bool get _dirty {
    final now = _values;
    return now.title != _initial.title ||
        now.notes != _initial.notes ||
        now.due != _initial.due ||
        now.time != _initial.time ||
        now.priority != _initial.priority ||
        now.status != _initial.status ||
        now.category != _initial.category ||
        now.tags.length != _initial.tags.length ||
        !now.tags.toSet().containsAll(_initial.tags) ||
        now.repeat != _initial.repeat ||
        now.focus != _initial.focus ||
        now.section != _initial.section ||
        now.estimate != _initial.estimate ||
        now.reminder != _initial.reminder ||
        now.person != _initial.person;
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final estimateText = _estimate.text.trim();
    final estimate = estimateText.isEmpty ? 0 : int.tryParse(estimateText);
    setState(() {
      _titleError = title.isEmpty ? TaskEditor.titleRequired : null;
      _estimateError = estimate == null || estimate < 0 || estimate > 100000
          ? 'Enter whole minutes, such as 30.'
          : null;
      _repeatError = _repeat.kind != RepeatKind.never && _due == null
          ? TaskEditor.repeatNeedsDate
          : null;
    });
    if (_titleError != null || _estimateError != null || _repeatError != null) {
      return;
    }

    final repo = ref.read(taskRepositoryProvider);
    final existing = widget.task;
    final today = ref.read(todayProvider);
    final keepFocusDate = existing?.focusDate != null && _focus;
    final values = TasksCompanion(
      title: Value(title),
      notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
      dueDate: Value(_due),
      dueTime: Value(_due == null ? null : _time),
      priority: Value(_priority),
      category: Value(_category),
      tags: Value(_tags),
      recurrence: Value(_due == null ? null : _repeat.toRule(_due!)),
      focusDate: Value(
        keepFocusDate ? existing!.focusDate : (_focus ? today : null),
      ),
      section: Value(_section),
      personId: Value(_person),
      estimatedMinutes: Value(estimate!),
      reminderMinutes: Value(
        _due == null || _reminder == null ? const [] : [_reminder!],
      ),
    );
    setState(() => _saving = true);
    try {
      final String id;
      if (existing == null) {
        id = await repo.add(values);
      } else {
        id = existing.id;
        await repo.edit(id, values);
      }
      if (_status != (existing?.status ?? TaskStatus.notStarted)) {
        await repo.setStatus(id, _status);
      }
      if (mounted) Navigator.of(context).pop(id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final existing = widget.task!;
    final repeats = existing.recurrence?.trim().isNotEmpty ?? false;
    final yes = await confirmDelete(
      context,
      title: TaskEditor.deleteTitle,
      message: repeats
          ? TaskEditor.deleteRepeatingMessage
          : TaskEditor.deleteMessage,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(taskRepositoryProvider).delete(existing.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    return EditorFrame(
      title: widget.task == null ? TaskEditor.newTitle : TaskEditor.editTitle,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      onDelete: widget.task == null ? null : _delete,
      children: [
        TextField(
          controller: _title,
          autofocus: widget.task == null,
          maxLength: 500,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Title',
            errorText: _titleError,
          ),
          onSubmitted: (_) => _save(),
        ),
        DateField(
          label: 'Due date',
          value: _due,
          onChanged: (d) => setState(() {
            _due = d;
            if (d == null) _time = null;
            _repeatError = null;
          }),
        ),
        TimeField(
          label: 'Due time',
          value: _time,
          enabled: _due != null,
          onChanged: (t) => setState(() => _time = t),
        ),
        RepeatField(
          value: _repeat,
          start: _due ?? today,
          onChanged: (r) => setState(() {
            _repeat = r;
            _repeatError = null;
          }),
        ),
        if (_repeatError != null)
          Text(
            _repeatError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        PickerRow(
          icon: Icons.notifications_outlined,
          label: 'Reminder',
          value: _reminder == null ? null : reminderChoices[_reminder],
          enabled: _due != null,
          onClear: () => setState(() => _reminder = null),
          onTap: () async {
            final picked = await showDialog<int>(
              context: context,
              builder: (context) => SimpleDialog(
                title: const Text('Reminder'),
                children: [
                  for (final MapEntry(:key, :value) in reminderChoices.entries)
                    SimpleDialogOption(
                      onPressed: () => Navigator.of(context).pop(key),
                      child: Text(value),
                    ),
                ],
              ),
            );
            if (picked != null) setState(() => _reminder = picked);
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.star_outline),
          title: const Text("On today's focus"),
          value: _focus,
          onChanged: (on) => setState(() => _focus = on),
        ),
        const FieldLabel('Priority'),
        SegmentedButton<TaskPriority>(
          segments: [
            for (final p in TaskPriority.values)
              ButtonSegment(value: p, label: Text(_capitalize(p.wire))),
          ],
          selected: {_priority},
          onSelectionChanged: (s) => setState(() => _priority = s.first),
        ),
        const FieldLabel('Status'),
        DropdownButtonFormField<TaskStatus>(
          initialValue: _status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            for (final s in TaskStatus.values)
              DropdownMenuItem(
                value: s,
                child: Text(_capitalize(s.wire.replaceAll('_', ' '))),
              ),
          ],
          onChanged: (s) => setState(() => _status = s ?? _status),
        ),
        CategoryPicker(
          value: _category,
          onChanged: (c) => setState(() => _category = c),
        ),
        TagPicker(value: _tags, onChanged: (t) => setState(() => _tags = t)),
        PersonPicker(
          value: _person,
          onChanged: (p) => setState(() => _person = p),
        ),
        const FieldLabel('Details'),
        DropdownButtonFormField<String?>(
          initialValue: _section,
          decoration: const InputDecoration(labelText: 'Planner section'),
          items: [
            const DropdownMenuItem(value: null, child: Text('None')),
            for (final MapEntry(:key, :value) in taskSections.entries)
              DropdownMenuItem(value: key, child: Text(value)),
          ],
          onChanged: (s) => setState(() => _section = s),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _estimate,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Estimated time',
            suffixText: 'minutes',
            errorText: _estimateError,
          ),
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

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
