import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:life_hub/features/lists/domain/list_logic.dart';
import 'package:material_ui/material_ui.dart';

/// What the new-list dialog asks for.
class NewListChoice {
  const NewListChoice(this.name, this.type, {this.templateId});

  final String name;
  final ListType type;

  /// The template to start from; null for a blank list.
  final String? templateId;
}

/// Asks for a new list's name and type, or a template to start from.
/// [templates] are the templates there are to pick from.
class NewListDialog extends StatefulWidget {
  const NewListDialog({required this.templates, this.template = false, super.key});

  static const title = 'New list';
  static const templateTitle = 'New template';
  static const nameLabel = 'Name';
  static const typeLabel = 'Type';
  static const startFromLabel = 'Start from';
  static const blank = 'Blank list';
  static const create = 'Create';

  final List<ListRecord> templates;

  /// Making a template rather than a list (no template to start from).
  final bool template;

  @override
  State<NewListDialog> createState() => _NewListDialogState();
}

class _NewListDialogState extends State<NewListDialog> {
  final _name = TextEditingController();
  var _type = ListType.todo;
  String? _templateId;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _pickTemplate(String? id) {
    setState(() {
      _templateId = id;
      final t = widget.templates.where((t) => t.id == id).firstOrNull;
      if (t != null) {
        _type = t.listType;
        if (_name.text.trim().isEmpty) _name.text = t.name;
      }
    });
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(NewListChoice(name, _type, templateId: _templateId));
  }

  @override
  Widget build(BuildContext context) {
    final fromTemplate = _templateId != null;
    return AlertDialog(
      title: Text(widget.template ? NewListDialog.templateTitle : NewListDialog.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: AppSizes.dialogMinWidth),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.template && widget.templates.isNotEmpty) ...[
                DropdownButtonFormField<String?>(
                  initialValue: _templateId,
                  decoration: const InputDecoration(labelText: NewListDialog.startFromLabel),
                  items: [
                    const DropdownMenuItem(value: null, child: Text(NewListDialog.blank)),
                    for (final t in widget.templates)
                      DropdownMenuItem(value: t.id, child: Text(t.name)),
                  ],
                  onChanged: _pickTemplate,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              TextField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: NewListDialog.nameLabel),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ListType>(
                key: ValueKey(_type),
                initialValue: _type,
                decoration: const InputDecoration(labelText: NewListDialog.typeLabel),
                items: [
                  for (final t in ListType.values) DropdownMenuItem(value: t, child: Text(t.label)),
                ],
                // A list started from a template keeps the template's type.
                onChanged: fromTemplate ? null : (t) => setState(() => _type = t ?? _type),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) => FilledButton(
            onPressed: _name.text.trim().isEmpty ? null : _submit,
            child: const Text(NewListDialog.create),
          ),
        ),
      ],
    );
  }
}

/// Asks for a name: renaming a list, or naming a template.
Future<String?> askForName(
  BuildContext context, {
  required String title,
  required String initial,
  String action = 'Save',
}) => showDialog<String>(
  context: context,
  builder: (context) => _NameDialog(title: title, initial: initial, action: action),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.initial, required this.action});

  final String title;
  final String initial;
  final String action;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (_name.text.trim().isEmpty) return;
    Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(labelText: NewListDialog.nameLabel),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ListenableBuilder(
        listenable: _name,
        builder: (context, _) => FilledButton(
          onPressed: _name.text.trim().isEmpty ? null : _submit,
          child: Text(widget.action),
        ),
      ),
    ],
  );
}

/// Asks before something is deleted. True when the user said yes.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
    false;

/// Edits one list item: name, quantity and unit, category, priority, due
/// date and notes. Saves (or deletes) through the list repository.
class ListItemEditor extends ConsumerStatefulWidget {
  const ListItemEditor({
    required this.item,
    required this.grocery,
    required this.categories,
    super.key,
  });

  static const title = 'Edit item';
  static const nameLabel = 'Item';
  static const quantityLabel = 'Quantity';
  static const unitLabel = 'Unit';
  static const categoryLabel = 'Category';
  static const aisleLabel = 'Aisle';
  static const notesLabel = 'Notes';
  static const dueLabel = 'Due date';
  static const priorityLabel = 'Priority';
  static const delete = 'Delete item';

  final ListItemRecord item;

  /// A grocery list: the category is an aisle.
  final bool grocery;

  /// Categories already used on the list, offered as choices.
  final List<String> categories;

  @override
  ConsumerState<ListItemEditor> createState() => _ListItemEditorState();
}

class _ListItemEditorState extends ConsumerState<ListItemEditor> {
  late final _name = TextEditingController(text: widget.item.name);
  late final _quantity = TextEditingController(text: widget.item.quantity ?? '');
  late final _unit = TextEditingController(text: widget.item.unit ?? '');
  late final _category = TextEditingController(text: widget.item.category ?? '');
  late final _notes = TextEditingController(text: widget.item.notes ?? '');
  late var _priority = widget.item.priority;
  late LocalDate? _due = widget.item.dueDate;

  @override
  void dispose() {
    for (final c in [_name, _quantity, _unit, _category, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    await ref
        .read(listRepositoryProvider)
        .updateItem(
          widget.item.id,
          name: _name.text,
          quantity: _quantity.text,
          unit: _unit.text,
          category: _category.text,
          notes: _notes.text,
          priority: _priority,
          dueDate: _due,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(listRepositoryProvider).deleteItem(widget.item.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = {if (widget.grocery) ...GroceryAisles.all, ...widget.categories}.toList();
    return AlertDialog(
      title: const Text(ListItemEditor.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppSizes.dialogMinWidth,
          maxWidth: AppSizes.dialogMaxWidth,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: ListItemEditor.nameLabel),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _quantity,
                      decoration: const InputDecoration(labelText: ListItemEditor.quantityLabel),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextField(
                      controller: _unit,
                      decoration: const InputDecoration(labelText: ListItemEditor.unitLabel),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _category,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: widget.grocery
                      ? ListItemEditor.aisleLabel
                      : ListItemEditor.categoryLabel,
                ),
              ),
              if (suggestions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                ListenableBuilder(
                  listenable: _category,
                  builder: (context, _) => Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final s in suggestions)
                        ChoiceChip(
                          label: Text(s),
                          selected: _category.text.trim().toLowerCase() == s.toLowerCase(),
                          onSelected: (on) => _category.text = on ? s : '',
                        ),
                    ],
                  ),
                ),
              ],
              const FieldLabel(ListItemEditor.priorityLabel),
              SegmentedButton<TaskPriority>(
                showSelectedIcon: false,
                segments: [
                  for (final p in TaskPriority.values)
                    ButtonSegment(value: p, label: Text(priorityLabel(p))),
                ],
                selected: {_priority},
                onSelectionChanged: (s) => setState(() => _priority = s.first),
              ),
              const SizedBox(height: AppSpacing.sm),
              DateField(
                label: ListItemEditor.dueLabel,
                value: _due,
                onChanged: (d) => setState(() => _due = d),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _notes,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: ListItemEditor.notesLabel),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => unawaited(_delete()),
          icon: const Icon(Icons.delete_outline),
          label: const Text(ListItemEditor.delete),
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) => FilledButton(
            onPressed: _name.text.trim().isEmpty ? null : () => unawaited(_save()),
            child: const Text('Save'),
          ),
        ),
      ],
    );
  }
}

/// "None", "Low", "Medium", "High".
String priorityLabel(TaskPriority p) => '${p.wire[0].toUpperCase()}${p.wire.substring(1)}';

/// Starts the list chosen in [choice] and returns its id: blank, or from
/// its template (renamed to the name given).
Future<String> createFromChoice(
  ListRepository lists,
  NewListChoice choice, {
  bool template = false,
}) {
  final from = choice.templateId;
  if (from != null) return lists.startFromTemplate(from, name: choice.name);
  return lists.addList(choice.name, type: choice.type, template: template);
}
