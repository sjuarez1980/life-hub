import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:life_hub/app/routing/app_section.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/household/data/maintenance_repository.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The Maintenance list's route.
final maintenanceListPath = '${AppSection.household.path}/maintenance';

/// One maintenance item's route.
String maintenancePath(String id) => '$maintenanceListPath/$id';

/// "Every 3 months · Last done Jan 10 · Front Range Heating".
String maintenanceSubtitle(MaintenanceItemRecord item, LocalDate today) => [
  intervalLabel(item.intervalCount, item.intervalUnit),
  if (item.lastCompleted case final last?) 'Last done ${shortDate(last, today)}',
  if ((item.providerName ?? '').isNotEmpty) item.providerName!,
].join(' · ');

/// Maintenance items in groups: overdue, due soon, later, no due date.
class MaintenanceList extends ConsumerWidget {
  const MaintenanceList({required this.items, super.key});

  final List<MaintenanceItemRecord> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final width = MediaQuery.sizeOf(context).width;
    final pad = width < AppSizes.maintenanceListMaxWidth ? AppSpacing.md : AppSpacing.lg;
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maintenanceListMaxWidth),
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.lg),
          children: [
            for (final (status, group) in groupMaintenance(items, today)) ...[
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
                child: Text(
                  '${status.label} (${group.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: status == MaintenanceStatus.overdue
                        ? theme.colorScheme.error
                        : PlannerColors.of(context).mutedText,
                  ),
                ),
              ),
              for (final item in group) MaintenanceTile(item: item, today: today),
            ],
          ],
        ),
      ),
    );
  }
}

/// One item: what it is, when it's due, how often, and a Mark done button.
class MaintenanceTile extends ConsumerWidget {
  const MaintenanceTile({required this.item, required this.today, super.key});

  final MaintenanceItemRecord item;
  final LocalDate today;

  static String markDoneTooltip(String name) => 'Mark $name done';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final overdue = isOverdue(item, today);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Icon(
          overdue ? Icons.warning_amber_rounded : Icons.home_repair_service_outlined,
          color: overdue ? theme.colorScheme.error : null,
        ),
        title: Text(item.name),
        subtitle: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: dueLabel(item, today),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: overdue ? theme.colorScheme.error : null,
                ),
              ),
              TextSpan(text: '\n${maintenanceSubtitle(item, today)}'),
            ],
          ),
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: markDoneTooltip(item.name),
          icon: const Icon(Icons.check_circle_outline),
          onPressed: () => unawaited(markDone(context, item)),
        ),
        onTap: () => context.go(maintenancePath(item.id)),
      ),
    );
  }
}

/// Asks when [item] was done (and the cost, notes and a receipt), records
/// it, and says when it is next due.
Future<void> markDone(BuildContext context, MaintenanceItemRecord item) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final next = await showDialog<LocalDate>(
    context: context,
    builder: (_) => MarkDoneDialog(item: item),
  );
  if (next != null) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Done. Next due ${EditorFormat.date(next)}.')));
  }
}

/// When it was done (today unless changed), what it cost, notes, and an
/// optional receipt. Closes with the next due day once saved.
class MarkDoneDialog extends ConsumerStatefulWidget {
  const MarkDoneDialog({required this.item, super.key});

  final MaintenanceItemRecord item;

  static const dateLabel = 'Done on';
  static const costLabel = 'Cost';
  static const notesLabel = 'Notes';
  static const receiptLabel = 'Attach receipt';
  static const saveLabel = 'Mark done';
  static const future = 'That day hasn’t come yet.';
  static const badCost = 'Type an amount, like 25 or 24.99.';
  static const tooBig = 'Receipts can be up to 20 MB.';

  static String title(String name) => 'Mark "$name" done';

  @override
  ConsumerState<MarkDoneDialog> createState() => _MarkDoneDialogState();
}

class _MarkDoneDialogState extends ConsumerState<MarkDoneDialog> {
  final _cost = TextEditingController();
  final _notes = TextEditingController();
  late LocalDate _date = ref.read(todayProvider);
  ReceiptFile? _receipt;
  String? _costError;
  String? _receiptError;
  bool _saving = false;

  @override
  void dispose() {
    _cost.dispose();
    _notes.dispose();
    super.dispose();
  }

  bool get _inFuture => _date.isAfter(ref.read(todayProvider));

  Future<void> _pick() async {
    final picked = await ref.read(noteFilePickerProvider)(image: false);
    if (picked == null || !mounted) return;
    setState(() {
      if (picked.bytes.length > MaintenanceRepository.maxReceiptBytes || picked.bytes.isEmpty) {
        _receiptError = MarkDoneDialog.tooBig;
        _receipt = null;
      } else {
        _receiptError = null;
        _receipt = (
          name: picked.name,
          bytes: picked.bytes,
          mimeType: picked.mimeType ?? NoteRepository.mimeTypeFor(picked.name),
        );
      }
    });
  }

  Future<void> _save() async {
    final text = _cost.text.trim();
    final cost = text.isEmpty ? null : parseCents(text);
    setState(() => _costError = text.isNotEmpty && cost == null ? MarkDoneDialog.badCost : null);
    if (_costError != null || _inFuture) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(maintenanceRepositoryProvider);
      await repo.markDone(
        widget.item.id,
        date: _date,
        costCents: cost,
        notes: _notes.text,
        receipt: _receipt,
      );
      final saved = await repo.find(widget.item.id);
      if (mounted) Navigator.of(context).pop(saved?.nextDue ?? _date);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;
    return AlertDialog(
      title: Text(MarkDoneDialog.title(widget.item.name)),
      content: SizedBox(
        width: AppSizes.dialogMaxWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DateField(
                label: MarkDoneDialog.dateLabel,
                value: _date,
                clearable: false,
                icon: Icons.task_alt,
                errorText: _inFuture ? MarkDoneDialog.future : null,
                onChanged: (d) => setState(() => _date = d ?? _date),
              ),
              TextField(
                controller: _cost,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: MarkDoneDialog.costLabel,
                  prefixText: '\$ ',
                  hintText: 'Optional',
                  errorText: _costError,
                ),
              ),
              TextField(
                controller: _notes,
                minLines: 1,
                maxLines: 4,
                maxLength: 5000,
                decoration: const InputDecoration(labelText: MarkDoneDialog.notesLabel),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: receipt == null
                    ? OutlinedButton.icon(
                        onPressed: _saving ? null : () => unawaited(_pick()),
                        icon: const Icon(Icons.receipt_long_outlined),
                        label: const Text(MarkDoneDialog.receiptLabel),
                      )
                    : InputChip(
                        avatar: const Icon(Icons.receipt_long_outlined),
                        label: Text(receipt.name),
                        onDeleted: () => setState(() => _receipt = null),
                        deleteButtonTooltipMessage: 'Remove receipt',
                      ),
              ),
              if (_receiptError != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    _receiptError!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : () => unawaited(_save()),
          child: const Text(MarkDoneDialog.saveLabel),
        ),
      ],
    );
  }
}

/// Opens the starter checklist; returns how many items were added.
Future<int?> showStarterChecklist(BuildContext context) =>
    showDialog<int>(context: context, builder: (_) => const StarterChecklistDialog());

/// Common Colorado home jobs to pick from. Nothing is added until the
/// person chooses; ones already added are marked.
class StarterChecklistDialog extends ConsumerStatefulWidget {
  const StarterChecklistDialog({super.key});

  static const title = 'Starter checklist';
  static const intro =
      'Common jobs for a Colorado home. Pick the ones that fit; seasonal ones '
      'start in their usual month, the rest are due today until you mark them done.';
  static const added = 'Added';

  static String addLabel(int n) => n == 0 ? 'Add' : 'Add $n';

  @override
  ConsumerState<StarterChecklistDialog> createState() => _StarterChecklistDialogState();
}

class _StarterChecklistDialogState extends ConsumerState<StarterChecklistDialog> {
  final _picked = <String>{};
  bool _saving = false;

  Future<void> _add() async {
    setState(() => _saving = true);
    try {
      final ids = await ref.read(maintenanceRepositoryProvider).addStarters([
        for (final s in starterTasks)
          if (_picked.contains(s.key)) s,
      ], ref.read(todayProvider));
      if (mounted) Navigator.of(context).pop(ids.length);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final have = ref.watch(starterKeysProvider).value ?? const <String>{};
    final muted = PlannerColors.of(context).mutedText;
    return AlertDialog(
      title: const Text(StarterChecklistDialog.title),
      content: SizedBox(
        width: AppSizes.dialogMaxWidth,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(StarterChecklistDialog.intro, style: TextStyle(color: muted)),
            const SizedBox(height: AppSpacing.sm),
            for (final s in starterTasks)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: have.contains(s.key) || _picked.contains(s.key),
                onChanged: have.contains(s.key) || _saving
                    ? null
                    : (on) =>
                          setState(() => on == true ? _picked.add(s.key) : _picked.remove(s.key)),
                title: Text(s.name),
                subtitle: Text(
                  [
                    if (have.contains(s.key)) StarterChecklistDialog.added,
                    intervalLabel(s.count, s.unit),
                    s.notes,
                  ].join(' · '),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _picked.isEmpty || _saving ? null : () => unawaited(_add()),
          child: Text(StarterChecklistDialog.addLabel(_picked.length)),
        ),
      ],
    );
  }
}
