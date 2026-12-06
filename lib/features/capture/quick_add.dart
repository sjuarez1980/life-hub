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
  bool get hasFullEditor => this == task || this == event || this == note;
}

/// What Quick Add was closed with.
sealed class QuickAddResult {
  const QuickAddResult();
}

/// Something was saved.
class QuickAddSaved extends QuickAddResult {
  const QuickAddSaved(this.type, {this.id, this.open = false});

  final CaptureType type;

  /// The saved record's id.
  final String? id;

  /// Open it straight away (a note's "More details").
  final bool open;
}

/// "More details": open the full editor with what was typed so far.
class QuickAddMore extends QuickAddResult {
  const QuickAddMore(this.type, this.title, this.date);

  final CaptureType type;
  final String title;
  final LocalDate? date;
}

/// Opens Quick Add and, after it, the full editor if asked for. Says what
/// was saved; a saved note can be opened from the message. [openNote]
/// shows a note on the Notes page (the shell passes the router's).
Future<void> openQuickAdd(
  BuildContext context, {
  CaptureType type = CaptureType.task,
  void Function(String noteId)? openNote,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final result = await showAdaptiveEditor<QuickAddResult>(
    context,
    fullHeight: false,
    builder: (_) => QuickAdd(initialType: type),
  );
  if (!context.mounted) return;
  CaptureType? saved;
  String? noteId;
  switch (result) {
    case null:
      break;
    case QuickAddSaved(:final type, :final id, :final open):
      if (open && id != null && openNote != null) {
        openNote(id);
        return;
      }
      saved = type;
      if (type == CaptureType.note) noteId = id;
    case QuickAddMore(:final type, :final title, :final date):
      final id = type == CaptureType.event
          ? await showEventEditor(context, title: title, date: date)
          : await showTaskEditor(context, title: title, due: date);
      if (id != null) saved = type;
  }
  if (saved != null) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(saved.added),
          action: noteId == null || openNote == null
              ? null
              : SnackBarAction(
                  label: QuickAdd.openNote,
                  onPressed: () => openNote(noteId!),
                ),
        ),
      );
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
  static const openNote = 'Open';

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

  /// Saves; with [open], a note opens in the full editor afterwards.
  Future<void> _save({bool open = false}) async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = QuickAdd.titleRequired);
      return;
    }
    setState(() => _saving = true);
    String? id;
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
                  // A reminder rings at its time; a dated task gets the
                  // default reminders from Settings.
                  reminderMinutes: Value(
                    _type == CaptureType.reminder
                        ? const [0]
                        : _date == null
                        ? const []
                        : _defaultReminders(),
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
                  reminderMinutes: Value(settings.defaultReminderMinutes),
                ),
                defaultZone: settings.timeZone,
              );
        case CaptureType.note:
          final details = _details.text.trim();
          id = await ref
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
      if (mounted) {
        Navigator.of(context).pop(QuickAddSaved(_type, id: id, open: open));
      }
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
              // A note's full editor is the Notes page: save it, then open it.
              onPressed: _type == CaptureType.note
                  ? () => _save(open: true)
                  : () => Navigator.of(context)
                        .pop(QuickAddMore(_type, _title.text.trim(), _date)),
            ),
          ),
      ],
    );
  }

  /// The quick-add list's id for the open planner, if one is open.
  List<int> _defaultReminders() =>
      ref.read(plannerSettingsProvider).value?.defaultReminderMinutes ??
      const [];

  String? _quickListIdOrNull() {
    try {
      return ListRepository.quickListId(ref.read(localWriterProvider).ownerId);
    } on StateError {
      return null;
    }
  }
}
