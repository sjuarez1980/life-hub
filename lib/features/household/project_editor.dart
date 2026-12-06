import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the project editor: a new project when [project] is null. Returns
/// the project's id once saved, or null when closed or deleted.
Future<String?> showProjectEditor(BuildContext context, {HomeProjectRecord? project}) =>
    showAdaptiveEditor<String>(context, builder: (_) => ProjectEditor(project: project));

/// A project's details: name, room, description, priority, budget, dates,
/// status and notes. Tasks, photos and materials are on its page.
class ProjectEditor extends ConsumerStatefulWidget {
  const ProjectEditor({this.project, super.key});

  final HomeProjectRecord? project;

  static const newTitle = 'New project';
  static const editTitle = 'Edit project';
  static const nameLabel = 'Project';
  static const areaLabel = 'Room or area';
  static const descriptionLabel = 'Description';
  static const priorityLabel = 'Priority';
  static const budgetLabel = 'Budget estimate';
  static const startLabel = 'Start';
  static const targetLabel = 'Target date';
  static const statusLabel = 'Status';
  static const notesLabel = 'Notes';
  static const nameRequired = 'Give the project a name.';
  static const badBudget = 'Type an amount, like 1250 or 1,250.50.';
  static const targetBeforeStart = 'The target date is before the start.';
  static const deleteTitle = 'Delete this project?';
  static const deleteMessage =
      'Its tasks and photos are deleted on every device. Its materials list '
      'stays in Lists.';

  @override
  ConsumerState<ProjectEditor> createState() => _ProjectEditorState();
}

class _ProjectEditorState extends ConsumerState<ProjectEditor> {
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _description;
  late final TextEditingController _budget;
  late final TextEditingController _notes;
  late TaskPriority _priority;
  late ProjectStatus _status;
  late LocalDate? _start;
  late LocalDate? _target;
  String? _nameError;
  String? _budgetError;
  bool _saving = false;
  late final List<Object?> _initial;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _name = TextEditingController(text: p?.name ?? '');
    _area = TextEditingController(text: p?.area ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _budget = TextEditingController(
      text: p?.budgetCents == null ? '' : formatCents(p!.budgetCents!).substring(1),
    );
    _notes = TextEditingController(text: p?.notes ?? '');
    _priority = p?.priority ?? TaskPriority.none;
    _status = p?.status ?? ProjectStatus.idea;
    _start = p?.startDate;
    _target = p?.targetDate;
    _initial = _snapshot();
    for (final c in _controllers) {
      c.addListener(() => setState(() {}));
    }
  }

  List<TextEditingController> get _controllers => [_name, _area, _description, _budget, _notes];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<Object?> _snapshot() => [
    for (final c in _controllers) c.text.trim(),
    _priority,
    _status,
    _start,
    _target,
  ];

  bool get _dirty {
    final now = _snapshot();
    for (var i = 0; i < now.length; i++) {
      if (now[i] != _initial[i]) return true;
    }
    return false;
  }

  bool get _datesWrong => _start != null && _target != null && _target!.isBefore(_start!);

  String? _text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    final budgetText = _budget.text.trim();
    final budget = parseCents(budgetText);
    setState(() {
      _nameError = _name.text.trim().isEmpty ? ProjectEditor.nameRequired : null;
      _budgetError = budgetText.isNotEmpty && budget == null ? ProjectEditor.badBudget : null;
    });
    if (_nameError != null || _budgetError != null || _datesWrong) return;
    final values = HomeProjectsCompanion(
      name: Value(_name.text.trim()),
      area: Value(_text(_area)),
      description: Value(_text(_description)),
      priority: Value(_priority),
      budgetCents: Value(budget),
      startDate: Value(_start),
      targetDate: Value(_target),
      notes: Value(_text(_notes)),
    );
    final repo = ref.read(homeProjectRepositoryProvider);
    setState(() => _saving = true);
    try {
      final existing = widget.project;
      final String id;
      if (existing == null) {
        id = await repo.add(values.copyWith(status: Value(_status)));
      } else {
        id = existing.id;
        await repo.edit(id, values);
        if (_status != existing.status) await repo.moveTo(id, _status);
      }
      if (mounted) Navigator.of(context).pop(id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final yes = await confirmDelete(
      context,
      title: ProjectEditor.deleteTitle,
      message: ProjectEditor.deleteMessage,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(homeProjectRepositoryProvider).delete(widget.project!.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    return EditorFrame(
      title: widget.project == null ? ProjectEditor.newTitle : ProjectEditor.editTitle,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      onDelete: widget.project == null ? null : _delete,
      children: [
        TextField(
          controller: _name,
          autofocus: widget.project == null,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: ProjectEditor.nameLabel,
            hintText: 'Paint the kitchen',
            errorText: _nameError,
          ),
        ),
        TextField(
          controller: _area,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: ProjectEditor.areaLabel,
            hintText: 'Kitchen',
          ),
        ),
        TextField(
          controller: _description,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(labelText: ProjectEditor.descriptionLabel),
        ),
        gap,
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(
              width: AppSizes.dialogMinWidth,
              child: DropdownButtonFormField<ProjectStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: ProjectEditor.statusLabel),
                items: [
                  for (final s in ProjectStatus.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (s) => setState(() => _status = s ?? _status),
              ),
            ),
            SizedBox(
              width: AppSizes.dialogMinWidth,
              child: DropdownButtonFormField<TaskPriority>(
                initialValue: _priority,
                decoration: const InputDecoration(labelText: ProjectEditor.priorityLabel),
                items: [
                  for (final p in TaskPriority.values)
                    DropdownMenuItem(
                      value: p,
                      child: Text('${p.wire[0].toUpperCase()}${p.wire.substring(1)}'),
                    ),
                ],
                onChanged: (p) => setState(() => _priority = p ?? _priority),
              ),
            ),
          ],
        ),
        gap,
        TextField(
          controller: _budget,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: ProjectEditor.budgetLabel,
            prefixText: '\$ ',
            hintText: 'Optional',
            errorText: _budgetError,
          ),
        ),
        gap,
        DateField(
          label: ProjectEditor.startLabel,
          value: _start,
          onChanged: (d) => setState(() => _start = d),
        ),
        DateField(
          label: ProjectEditor.targetLabel,
          value: _target,
          icon: Icons.flag_outlined,
          errorText: _datesWrong ? ProjectEditor.targetBeforeStart : null,
          onChanged: (d) => setState(() => _target = d),
        ),
        gap,
        TextField(
          controller: _notes,
          minLines: 2,
          maxLines: 6,
          decoration: const InputDecoration(labelText: ProjectEditor.notesLabel),
        ),
      ],
    );
  }
}
