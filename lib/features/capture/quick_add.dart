import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// What Quick Add can make.
enum CaptureType {
  task('Task', 'What needs doing?', Icons.check_box_outlined),
  event('Event', 'Event title', Icons.event_outlined),
  note('Note', 'Note title', Icons.sticky_note_2_outlined),
  listItem('List item', 'Item', Icons.checklist),
  reminder('Reminder', 'Remind me to…', Icons.notifications_outlined);

  const CaptureType(this.label, this.hint, this.icon);

  final String label;
  final String hint;
  final IconData icon;

  /// Shown after saving, such as "Task added".
  String get added => '$label added';

  bool get hasDate => this == task || this == event || this == reminder;
  bool get hasFullEditor => this == task || this == event;
}

/// What Quick Add was closed with.
sealed class QuickAddResult {
  const QuickAddResult();
}

/// Something was saved.
class QuickAddSaved extends QuickAddResult {
  const QuickAddSaved(this.type);

  final CaptureType type;
}

/// "More details": open the full editor with what was typed so far.
class QuickAddMore extends QuickAddResult {
  const QuickAddMore(this.type, this.title, this.date);

  final CaptureType type;
  final String title;
  final LocalDate? date;
}

/// Opens Quick Add and, after it, the full editor if asked for. Says what
/// was saved.
Future<void> openQuickAdd(
  BuildContext context, {
  CaptureType type = CaptureType.task,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final result = await showAdaptiveEditor<QuickAddResult>(
    context,
    fullHeight: false,
    builder: (_) => QuickAdd(initialType: type),
  );
  if (!context.mounted) return;
  CaptureType? saved;
  switch (result) {
    case null:
      break;
    case QuickAddSaved(:final type):
      saved = type;
    case QuickAddMore(:final type, :final title, :final date):
      final id = type == CaptureType.event
          ? await showEventEditor(context, title: title, date: date)
          : await showTaskEditor(context, title: title, due: date);
      if (id != null) saved = type;
  }
  if (saved != null) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(saved.added)));
  }
}

/// Quick capture: pick a type, type a title, save in one tap. Dates start
/// as today with no time; everything else can be filled in later.
class QuickAdd extends ConsumerStatefulWidget {
  const QuickAdd({this.initialType = CaptureType.task, super.key});

  final CaptureType initialType;

  static const title = 'Quick add';
  static const titleRequired = 'Type a title first.';
  static const moreDetails = 'More details';
  static const noDate = 'No date';
  static const noTime = 'No time';
  static const allDay = 'All day';

  @override
  ConsumerState<QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<QuickAdd> {
  final _title = TextEditingController();
  final _details = TextEditingController();
  late CaptureType _type = widget.initialType;
  late LocalDate? _date = ref.read(todayProvider);
  String? _time;
  String? _listId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    _details.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _title.text.trim().isNotEmpty || _details.text.trim().isNotEmpty;

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = QuickAdd.titleRequired);
      return;
    }
    setState(() => _saving = true);
    try {
      switch (_type) {
        case CaptureType.task:
        case CaptureType.reminder:
          await ref
              .read(taskRepositoryProvider)
              .add(
                TasksCompanion(
                  title: Value(title),
                  dueDate: Value(_date),
                  dueTime: Value(_date == null ? null : _time),
                  reminderMinutes: Value(
                    _type == CaptureType.reminder ? const [0] : const [],
                  ),
                ),
              );
        case CaptureType.event:
          final settings = await ref
              .read(userSettingsRepositoryProvider)
              .read();
          final date = _date ?? ref.read<LocalDate>(todayProvider);
          final timed = _time != null;
          await ref
              .read(eventRepositoryProvider)
              .add(
                CalendarEventsCompanion(
                  title: Value(title),
                  startDate: Value(date),
                  allDay: Value(!timed),
                  startTime: Value(_time),
                ),
                defaultZone: settings.timeZone,
              );
        case CaptureType.note:
          final details = _details.text.trim();
          await ref
              .read(noteRepositoryProvider)
              .add(
                NotesCompanion(
                  title: Value(title),
                  content: Value(details.isEmpty ? null : details),
                ),
              );
        case CaptureType.listItem:
          await ref
              .read(listRepositoryProvider)
              .addItem(title, listId: _listId);
      }
      if (mounted) Navigator.of(context).pop(QuickAddSaved(_type));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate() async {
    final initial = _date ?? ref.read<LocalDate>(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null) setState(() => _date = LocalDate.fromDateTime(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          EditorFormat.parseTime(_time) ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _time = EditorFormat.hhmm(picked));
  }

  String _dateLabel(LocalDate today) {
    final d = _date;
    if (d == null) return QuickAdd.noDate;
    if (d == today) return 'Today';
    if (d == today.addDays(1)) return 'Tomorrow';
    return EditorFormat.date(d);
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final lists = ref.watch(listsProvider).value ?? const <ListRecord>[];
    final quickId = _quickListIdOrNull();
    final listValue = _listId != quickId && lists.any((l) => l.id == _listId)
        ? _listId
        : null;
    return EditorFrame(
      title: QuickAdd.title,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      scroll: false,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final type in CaptureType.values)
              ChoiceChip(
                avatar: Icon(type.icon),
                label: Text(type.label),
                selected: _type == type,
                onSelected: (_) => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _title,
          autofocus: true,
          maxLength: 500,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(labelText: _type.hint, errorText: _error),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _save(),
        ),
        if (_type.hasDate)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InputChip(
                avatar: const Icon(Icons.event_outlined),
                label: Text(_dateLabel(today)),
                onPressed: _pickDate,
                // An event always has a date.
                onDeleted: _date == null || _type == CaptureType.event
                    ? null
                    : () => setState(() {
                        _date = null;
                        _time = null;
                      }),
                deleteButtonTooltipMessage: 'No date',
              ),
              InputChip(
                avatar: const Icon(Icons.schedule),
                label: Text(
                  _time == null
                      ? (_type == CaptureType.event
                            ? QuickAdd.allDay
                            : QuickAdd.noTime)
                      : EditorFormat.time(context, _time!),
                ),
                isEnabled: _date != null || _type == CaptureType.event,
                onPressed: _pickTime,
                onDeleted: _time == null
                    ? null
                    : () => setState(() => _time = null),
                deleteButtonTooltipMessage: 'No time',
              ),
            ],
          ),
        if (_type == CaptureType.note)
          TextField(
            controller: _details,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Details (optional)'),
          ),
        if (_type == CaptureType.listItem)
          DropdownButtonFormField<String?>(
            initialValue: listValue,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'List'),
            items: [
              // None chosen: the quick-add list, made on first use.
              DropdownMenuItem(
                value: null,
                child: Text(
                  lists.any((l) => l.id == quickId)
                      ? ListRepository.quickListName
                      : '${ListRepository.quickListName} (new list)',
                ),
              ),
              for (final list in lists)
                if (list.id != quickId)
                  DropdownMenuItem(
                    value: list.id,
                    child: Text(list.name, overflow: TextOverflow.ellipsis),
                  ),
            ],
            onChanged: (id) => setState(() => _listId = id),
          ),
        if (_type.hasFullEditor)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.tune),
              label: const Text(QuickAdd.moreDetails),
              onPressed: () =>
                  Navigator.of(context)
                      .pop(QuickAddMore(_type, _title.text.trim(), _date)),
            ),
          ),
      ],
    );
  }

  /// The quick-add list's id for the open planner, if one is open.
  String? _quickListIdOrNull() {
    try {
      return ListRepository.quickListId(ref.read(localWriterProvider).ownerId);
    } on StateError {
      return null;
    }
  }
}
