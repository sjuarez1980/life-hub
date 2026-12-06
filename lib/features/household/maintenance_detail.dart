import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/card_columns.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/maintenance_editor.dart';
import 'package:life_hub/features/household/maintenance_providers.dart';
import 'package:life_hub/features/household/maintenance_views.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/notes/notes_list.dart' show formatBytes;
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// One maintenance item: when it is due, who does it, notes, its history
/// and its receipts.
class MaintenanceDetail extends ConsumerWidget {
  const MaintenanceDetail({required this.itemId, required this.onBack, super.key});

  static const gone = 'This item was deleted.';
  static const backTooltip = 'Back to Maintenance';
  static const editTooltip = 'Edit item';

  final String itemId;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(maintenanceItemProvider(itemId));
    final item = value.value;
    final back = IconButton(
      tooltip: backTooltip,
      icon: const Icon(Icons.arrow_back),
      onPressed: onBack,
    );
    if (item == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          back,
          Expanded(
            child: Center(
              child: value.isLoading ? const CircularProgressIndicator() : const Text(gone),
            ),
          ),
        ],
      );
    }
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        Row(
          children: [
            back,
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: theme.textTheme.headlineSmall),
                  Text(
                    intervalLabel(item.intervalCount, item.intervalUnit),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: PlannerColors.of(context).mutedText,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: editTooltip,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => unawaited(showMaintenanceEditor(context, item: item)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        CardColumns(
          children: [
            MaintenanceScheduleCard(item: item, today: today),
            MaintenanceHistoryCard(item: item),
            MaintenanceProviderCard(item: item),
            MaintenanceReceiptsCard(item: item),
            if ((item.notes ?? '').isNotEmpty)
              PlannerCard(title: 'Notes', icon: Icons.notes_outlined, child: Text(item.notes!)),
          ],
        ),
      ],
    );
  }
}

/// When it is next due (red when overdue), when it was last done, and
/// Mark done.
class MaintenanceScheduleCard extends StatelessWidget {
  const MaintenanceScheduleCard({required this.item, required this.today, super.key});

  final MaintenanceItemRecord item;
  final LocalDate today;

  static const title = 'Schedule';
  static const markDoneLabel = 'Mark done';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdue = isOverdue(item, today);
    final next = item.nextDue;
    final last = item.lastCompleted;
    return PlannerCard(
      title: title,
      icon: Icons.event_repeat_outlined,
      tone: overdue ? PlannerCardTone.blush : PlannerCardTone.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dueLabel(item, today),
            style: theme.textTheme.titleLarge?.copyWith(
              color: overdue ? theme.colorScheme.error : null,
            ),
          ),
          if (next != null) Text('Next due ${EditorFormat.date(next)}'),
          Text(last == null ? 'Not done yet' : 'Last done ${EditorFormat.date(last)}'),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            onPressed: () => unawaited(markDone(context, item)),
            icon: const Icon(Icons.check),
            label: const Text(markDoneLabel),
          ),
        ],
      ),
    );
  }
}

/// Who does the work, with a copyable phone number.
class MaintenanceProviderCard extends StatelessWidget {
  const MaintenanceProviderCard({required this.item, super.key});

  final MaintenanceItemRecord item;

  static const title = 'Service provider';
  static const none = 'No provider saved. Add one with Edit.';
  static const copyTooltip = 'Copy phone number';
  static const copied = 'Phone number copied.';

  @override
  Widget build(BuildContext context) {
    final name = item.providerName ?? '';
    final phone = item.providerPhone ?? '';
    return PlannerCard(
      title: title,
      icon: Icons.handyman_outlined,
      child: name.isEmpty && phone.isEmpty
          ? Text(none, style: TextStyle(color: PlannerColors.of(context).mutedText))
          : ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(name.isEmpty ? phone : name),
              subtitle: name.isEmpty || phone.isEmpty ? null : Text(phone),
              trailing: phone.isEmpty
                  ? null
                  : IconButton(
                      tooltip: copyTooltip,
                      icon: const Icon(Icons.copy_outlined),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: phone));
                        if (context.mounted) {
                          ScaffoldMessenger.maybeOf(context)
                            ?..hideCurrentSnackBar()
                            ..showSnackBar(const SnackBar(content: Text(copied)));
                        }
                      },
                    ),
            ),
    );
  }
}

/// Each time it was done: date, cost, notes and whether a receipt came
/// with it, newest first, with the total spent.
class MaintenanceHistoryCard extends ConsumerWidget {
  const MaintenanceHistoryCard({required this.item, super.key});

  final MaintenanceItemRecord item;

  static const title = 'History';
  static const empty = 'Nothing recorded yet. Mark it done to start its history.';
  static const deleteTitle = 'Delete this entry?';

  static String deleteTooltip(String date) => 'Delete entry for $date';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs =
        ref.watch(maintenanceLogsProvider(item.id)).value ?? const <MaintenanceLogRecord>[];
    final receipts =
        ref.watch(maintenanceReceiptsProvider(item.id)).value ?? const <MaintenanceReceiptRecord>[];
    final withReceipt = {
      for (final r in receipts)
        if (r.logId != null) r.logId!,
    };
    final muted = PlannerColors.of(context).mutedText;
    final spent = totalCost(logs);
    return PlannerCard(
      title: title,
      icon: Icons.history,
      child: logs.isEmpty
          ? Text(empty, style: TextStyle(color: muted))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  [
                    logs.length == 1 ? 'Done once' : 'Done ${logs.length} times',
                    if (spent > 0) '${formatCents(spent)} spent',
                  ].join(' · '),
                  style: TextStyle(color: muted),
                ),
                for (final log in logs)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      withReceipt.contains(log.id) ? Icons.receipt_long_outlined : Icons.task_alt,
                    ),
                    title: Text(
                      [
                        EditorFormat.date(log.date),
                        if (log.costCents != null) formatCents(log.costCents!),
                      ].join(' · '),
                    ),
                    subtitle: log.notes == null ? null : Text(log.notes!),
                    trailing: IconButton(
                      tooltip: deleteTooltip(EditorFormat.date(log.date)),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final yes = await confirmDelete(
                          context,
                          title: deleteTitle,
                          message: withReceipt.contains(log.id)
                              ? 'Its receipt is deleted too, on every device.'
                              : 'It is removed on every device.',
                        );
                        if (yes) await ref.read(maintenanceRepositoryProvider).deleteLog(log.id);
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}

/// The item's receipts: images show a preview and open large; other files
/// show their name and size.
class MaintenanceReceiptsCard extends ConsumerWidget {
  const MaintenanceReceiptsCard({required this.item, super.key});

  final MaintenanceItemRecord item;

  static const title = 'Receipts';
  static const addLabel = 'Add receipt';
  static const empty = 'Keep receipts, warranties and invoices here.';
  static const tooBig = 'Receipts can be up to 20 MB.';
  static const deleteTitle = 'Delete this receipt?';

  static String removeTooltip(String name) => 'Delete $name';

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final picked = await ref.read(noteFilePickerProvider)(image: false);
    if (picked == null || !context.mounted) return;
    if (picked.bytes.isEmpty || picked.bytes.length > 20 * 1024 * 1024) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text(tooBig)));
      return;
    }
    await ref.read(maintenanceRepositoryProvider).addReceipt(item.id, (
      name: picked.name,
      bytes: picked.bytes,
      mimeType: picked.mimeType ?? NoteRepository.mimeTypeFor(picked.name),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receipts =
        ref.watch(maintenanceReceiptsProvider(item.id)).value ?? const <MaintenanceReceiptRecord>[];
    return PlannerCard(
      title: title,
      icon: Icons.receipt_long_outlined,
      action: PlannerCardAction(label: addLabel, onPressed: () => unawaited(_add(context, ref))),
      child: receipts.isEmpty
          ? Text(empty, style: TextStyle(color: PlannerColors.of(context).mutedText))
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [for (final r in receipts) ReceiptTile(receipt: r)],
            ),
    );
  }
}

bool _isImage(MaintenanceReceiptRecord r) =>
    const {'image/jpeg', 'image/png', 'image/gif', 'image/webp'}.contains(r.mimeType);

/// One receipt: a preview for images, a file icon otherwise; name, size
/// and Delete.
class ReceiptTile extends ConsumerWidget {
  const ReceiptTile({required this.receipt, super.key});

  final MaintenanceReceiptRecord receipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final planner = PlannerColors.of(context);
    final image = _isImage(receipt);
    final bytes = image ? ref.watch(receiptBytesProvider(receipt.id)) : null;
    final data = bytes?.value;
    final Widget preview;
    if (data != null) {
      preview = Image.memory(
        data,
        fit: BoxFit.cover,
        semanticLabel: receipt.name,
        errorBuilder: (_, _, _) =>
            Icon(Icons.broken_image_outlined, size: AppSizes.iconLg, color: planner.mutedText),
      );
    } else if (bytes?.isLoading ?? false) {
      preview = const Center(child: CircularProgressIndicator());
    } else {
      preview = Icon(
        image ? Icons.cloud_download_outlined : Icons.insert_drive_file_outlined,
        size: AppSizes.iconLg,
        color: planner.mutedText,
      );
    }
    return SizedBox(
      width: AppSizes.attachmentTile,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: data == null
              ? null
              : () => unawaited(
                  showDialog<void>(
                    context: context,
                    builder: (context) => Dialog(
                      clipBehavior: Clip.antiAlias,
                      child: InteractiveViewer(
                        child: Image.memory(data, semanticLabel: receipt.name),
                      ),
                    ),
                  ),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: AppSizes.attachmentPreview, child: preview),
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            receipt.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium,
                          ),
                          Text(
                            formatBytes(receipt.size),
                            style: theme.textTheme.labelSmall?.copyWith(color: planner.mutedText),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: MaintenanceReceiptsCard.removeTooltip(receipt.name),
                      icon: const Icon(Icons.close, size: AppSizes.iconSm),
                      onPressed: () async {
                        final yes = await confirmDelete(
                          context,
                          title: MaintenanceReceiptsCard.deleteTitle,
                          message: 'It is removed on every device.',
                        );
                        if (yes) {
                          await ref.read(maintenanceRepositoryProvider).removeReceipt(receipt.id);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
