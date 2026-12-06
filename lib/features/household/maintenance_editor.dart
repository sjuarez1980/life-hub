import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the maintenance item editor: a new item when [item] is null.
/// Returns the item's id once saved, or null when closed or deleted.
Future<String?> showMaintenanceEditor(BuildContext context, {MaintenanceItemRecord? item}) =>
    showAdaptiveEditor<String>(context, builder: (_) => MaintenanceEditor(item: item));

/// A maintenance item's details: what it is, how often, when it was last
/// done (or first due), who does it, and notes. History and receipts are
/// on its page.
class MaintenanceEditor extends ConsumerStatefulWidget {
  const MaintenanceEditor({this.item, super.key});

  final MaintenanceItemRecord? item;

  static const newTitle = 'New maintenance item';
  static const editTitle = 'Edit maintenance item';
  static const nameLabel = 'Item or system';
  static const everyLabel = 'Every';
  static const unitLabel = 'Unit';
  static const lastLabel = 'Last done';
  static const firstDueLabel = 'First due';
  static const providerLabel = 'Service provider';
  static const phoneLabel = 'Provider phone';
  static const notesLabel = 'Notes';
  static const nameRequired = 'Say what needs doing.';
  static const badInterval = 'A whole number from 1 to 1000.';
  static const futureLast = 'Last done can’t be in the future.';
  static const deleteTitle = 'Delete this item?';
  static const deleteMessage = 'Its history and receipts are deleted on every device.';

  @override
  ConsumerState<MaintenanceEditor> createState() => _MaintenanceEditorState();
}

class _MaintenanceEditorState extends ConsumerState<MaintenanceEditor> {
  late final TextEditingController _name;
  late final TextEditingController _count;
  late final TextEditingController _provider;
  late final TextEditingController _phone;
  late final TextEditingController _notes;
  late IntervalUnit _unit;
  late LocalDate? _last;
  late LocalDate? _firstDue;
  String? _nameError;
  String? _countError;
  bool _saving = false;
  late final List<Object?> _initial;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _name = TextEditingController(text: i?.name ?? '');
    _count = TextEditingController(text: '${i?.intervalCount ?? 1}');
    _provider = TextEditingController(text: i?.providerName ?? '');
    _phone = TextEditingController(text: i?.providerPhone ?? '');
    _notes = TextEditingController(text: i?.notes ?? '');
    _unit = i?.intervalUnit ?? IntervalUnit.years;
    _last = i?.lastCompleted;
    _firstDue = i == null ? ref.read(todayProvider) : i.nextDue;
    _initial = _snapshot();
    for (final c in _controllers) {
      c.addListener(() => setState(() {}));
    }
  }

  List<TextEditingController> get _controllers => [_name, _count, _provider, _phone, _notes];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<Object?> _snapshot() => [
    for (final c in _controllers) c.text.trim(),
    _unit,
    _last,
    _firstDue,
  ];

  bool get _dirty {
    final now = _snapshot();
    for (var i = 0; i < now.length; i++) {
      if (now[i] != _initial[i]) return true;
    }
    return false;
  }

  int? get _countValue {
    final n = int.tryParse(_count.text.trim());
    return n == null || n < 1 || n > 1000 ? null : n;
  }

  bool get _lastInFuture => _last != null && _last!.isAfter(ref.read(todayProvider));

  String? _text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    final count = _countValue;
    setState(() {
      _nameError = _name.text.trim().isEmpty ? MaintenanceEditor.nameRequired : null;
      _countError = count == null ? MaintenanceEditor.badInterval : null;
    });
    if (_nameError != null || count == null || _lastInFuture) return;
    final values = MaintenanceItemsCompanion(
      name: Value(_name.text.trim()),
      intervalCount: Value(count),
      intervalUnit: Value(_unit),
      lastCompleted: Value(_last),
      providerName: Value(_text(_provider)),
      providerPhone: Value(_text(_phone)),
      notes: Value(_text(_notes)),
      // With a last done day the next due day is worked out from it.
      nextDue: _last == null ? Value(_firstDue) : const Value.absent(),
    );
    final repo = ref.read(maintenanceRepositoryProvider);
    setState(() => _saving = true);
    try {
      final existing = widget.item;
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
      title: MaintenanceEditor.deleteTitle,
      message: MaintenanceEditor.deleteMessage,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(maintenanceRepositoryProvider).delete(widget.item!.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    final count = _countValue;
    final last = _last;
    final next = last == null || count == null ? null : nextDueAfter(last, count, _unit);
    final n = count ?? 2;
    return EditorFrame(
      title: widget.item == null ? MaintenanceEditor.newTitle : MaintenanceEditor.editTitle,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      onDelete: widget.item == null ? null : _delete,
      children: [
        TextField(
          controller: _name,
          autofocus: widget.item == null,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: MaintenanceEditor.nameLabel,
            hintText: 'Replace furnace filter',
            errorText: _nameError,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _count,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: MaintenanceEditor.everyLabel,
                  errorText: _countError,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<IntervalUnit>(
                initialValue: _unit,
                decoration: const InputDecoration(labelText: MaintenanceEditor.unitLabel),
                items: [
                  for (final u in IntervalUnit.values)
                    DropdownMenuItem(value: u, child: Text(n == 1 ? u.one : u.many)),
                ],
                onChanged: (u) => setState(() => _unit = u ?? _unit),
              ),
            ),
          ],
        ),
        gap,
        DateField(
          label: MaintenanceEditor.lastLabel,
          value: _last,
          icon: Icons.task_alt,
          errorText: _lastInFuture ? MaintenanceEditor.futureLast : null,
          onChanged: (d) => setState(() => _last = d),
        ),
        if (last == null)
          DateField(
            label: MaintenanceEditor.firstDueLabel,
            value: _firstDue,
            onChanged: (d) => setState(() => _firstDue = d),
          )
        else if (next != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Text('Next due ${EditorFormat.date(next)}'),
          ),
        gap,
        TextField(
          controller: _provider,
          maxLength: 200,
          decoration: const InputDecoration(
            labelText: MaintenanceEditor.providerLabel,
            hintText: 'Optional',
          ),
        ),
        TextField(
          controller: _phone,
          maxLength: 50,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: MaintenanceEditor.phoneLabel),
        ),
        TextField(
          controller: _notes,
          minLines: 2,
          maxLines: 6,
          decoration: const InputDecoration(labelText: MaintenanceEditor.notesLabel),
        ),
      ],
    );
  }
}
