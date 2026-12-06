import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/household/data/inventory_repository.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';
import 'package:life_hub/features/household/routine_providers.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The inventory tab's route.
const inventoryListPath = '/household/inventory';

/// Where items with no location are listed.
const noLocation = 'No location';

/// "Qty 2 · $899 · Bought Jun 1, 2025".
String inventorySubtitle(InventoryItemRecord i) => [
  if (i.quantity != null && i.quantity != 1) 'Qty ${i.quantity}',
  if (i.priceCents != null) formatCents(i.priceCents!),
  if (i.purchaseDate != null) 'Bought ${EditorFormat.date(i.purchaseDate!)}',
].join(' · ');

/// The inventory by location, each item with its warranty (red within 30
/// days of ending).
class InventoryList extends ConsumerWidget {
  const InventoryList({required this.items, super.key});

  final List<InventoryItemRecord> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final pad = width < AppSizes.maintenanceListMaxWidth ? AppSpacing.md : AppSpacing.lg;
    final groups = <String, List<InventoryItemRecord>>{};
    for (final i in items) {
      final where = (i.location ?? '').trim();
      groups.putIfAbsent(where.isEmpty ? noLocation : where, () => []).add(i);
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maintenanceListMaxWidth),
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.lg),
          children: [
            for (final MapEntry(key: where, value: list) in groups.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
                child: Text(
                  '$where (${list.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: PlannerColors.of(context).mutedText,
                  ),
                ),
              ),
              for (final item in list) InventoryTile(item: item, today: today),
            ],
          ],
        ),
      ),
    );
  }
}

/// One item: name, quantity, price, purchase and warranty; tap to edit.
class InventoryTile extends StatelessWidget {
  const InventoryTile({required this.item, required this.today, super.key});

  final InventoryItemRecord item;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final end = item.warrantyEnd;
    final soon = end != null && warrantiesEndingSoon([item], today).isNotEmpty;
    final subtitle = inventorySubtitle(item);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Icon(
          item.receiptName == null ? Icons.inventory_2_outlined : Icons.receipt_long_outlined,
        ),
        title: Text(item.name),
        subtitle: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: subtitle),
              if (end != null)
                TextSpan(
                  text: '${subtitle.isEmpty ? '' : '\n'}${warrantyLabel(end, today)}',
                  style: soon ? TextStyle(color: scheme.error, fontWeight: FontWeight.w600) : null,
                ),
            ],
          ),
        ),
        onTap: () => unawaited(showInventoryEditor(context, item: item)),
      ),
    );
  }
}

/// Opens the inventory editor: a new item when [item] is null.
Future<String?> showInventoryEditor(BuildContext context, {InventoryItemRecord? item}) =>
    showAdaptiveEditor<String>(context, builder: (_) => InventoryEditor(item: item));

/// An item's name, location, quantity, purchase, price, warranty, receipt
/// and notes.
class InventoryEditor extends ConsumerStatefulWidget {
  const InventoryEditor({this.item, super.key});

  final InventoryItemRecord? item;

  static const newTitle = 'New inventory item';
  static const editTitle = 'Edit inventory item';
  static const nameLabel = 'Item';
  static const locationLabel = 'Location';
  static const quantityLabel = 'Quantity';
  static const purchasedLabel = 'Purchased';
  static const priceLabel = 'Price';
  static const warrantyLabel = 'Warranty ends';
  static const notesLabel = 'Notes';
  static const attachLabel = 'Attach receipt';
  static const replaceLabel = 'Replace receipt';
  static const nameRequired = 'Say what the item is.';
  static const badPrice = 'Type an amount, like 899 or 899.99.';
  static const tooBig = 'Receipts can be up to 20 MB.';
  static const deleteTitle = 'Delete this item?';
  static const deleteMessage = 'It and its receipt are deleted on every device.';

  @override
  ConsumerState<InventoryEditor> createState() => _InventoryEditorState();
}

class _InventoryEditorState extends ConsumerState<InventoryEditor> {
  late final TextEditingController _name;
  late final TextEditingController _location;
  late final TextEditingController _quantity;
  late final TextEditingController _price;
  late final TextEditingController _notes;
  late LocalDate? _purchased;
  late LocalDate? _warranty;
  InventoryReceipt? _receipt;
  String? _nameError;
  String? _priceError;
  String? _receiptError;
  bool _saving = false;
  late final List<Object?> _initial;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _name = TextEditingController(text: i?.name ?? '');
    _location = TextEditingController(text: i?.location ?? '');
    _quantity = TextEditingController(text: '${i?.quantity ?? 1}');
    _price = TextEditingController(
      text: i?.priceCents == null ? '' : formatCents(i!.priceCents!).substring(1),
    );
    _notes = TextEditingController(text: i?.notes ?? '');
    _purchased = i?.purchaseDate;
    _warranty = i?.warrantyEnd;
    _initial = _snapshot();
    for (final c in _controllers) {
      c.addListener(() => setState(() {}));
    }
  }

  List<TextEditingController> get _controllers => [_name, _location, _quantity, _price, _notes];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<Object?> _snapshot() => [
    for (final c in _controllers) c.text.trim(),
    _purchased,
    _warranty,
    _receipt?.name,
  ];

  bool get _dirty {
    final now = _snapshot();
    for (var i = 0; i < now.length; i++) {
      if (now[i] != _initial[i]) return true;
    }
    return false;
  }

  String? _text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _pick() async {
    final picked = await ref.read(noteFilePickerProvider)(image: false);
    if (picked == null || !mounted) return;
    setState(() {
      if (picked.bytes.isEmpty || picked.bytes.length > InventoryRepository.maxReceiptBytes) {
        _receiptError = InventoryEditor.tooBig;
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
    final priceText = _price.text.trim();
    final price = priceText.isEmpty ? null : parseCents(priceText);
    setState(() {
      _nameError = _name.text.trim().isEmpty ? InventoryEditor.nameRequired : null;
      _priceError = priceText.isNotEmpty && price == null ? InventoryEditor.badPrice : null;
    });
    if (_nameError != null || _priceError != null) return;
    final values = InventoryItemsCompanion(
      name: Value(_name.text.trim()),
      location: Value(_text(_location)),
      quantity: Value(int.tryParse(_quantity.text.trim())),
      priceCents: Value(price),
      purchaseDate: Value(_purchased),
      warrantyEnd: Value(_warranty),
      notes: Value(_text(_notes)),
    );
    final repo = ref.read(inventoryRepositoryProvider);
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
      if (_receipt case final r?) await repo.attachReceipt(id, r);
      ref.invalidate(inventoryReceiptBytesProvider(id));
      if (mounted) Navigator.of(context).pop(id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final yes = await confirmDelete(
      context,
      title: InventoryEditor.deleteTitle,
      message: InventoryEditor.deleteMessage,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(inventoryRepositoryProvider).delete(widget.item!.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    final item = widget.item;
    final saved = item?.receiptName;
    final picked = _receipt;
    return EditorFrame(
      title: item == null ? InventoryEditor.newTitle : InventoryEditor.editTitle,
      dirty: _dirty,
      saving: _saving,
      onSave: _save,
      onDelete: item == null ? null : _delete,
      children: [
        TextField(
          controller: _name,
          autofocus: item == null,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: InventoryEditor.nameLabel,
            hintText: 'Dishwasher',
            errorText: _nameError,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _location,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: InventoryEditor.locationLabel,
                  hintText: 'Kitchen',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: InventoryEditor.quantityLabel),
              ),
            ),
          ],
        ),
        TextField(
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: InventoryEditor.priceLabel,
            prefixText: '\$ ',
            hintText: 'Optional',
            errorText: _priceError,
          ),
        ),
        gap,
        DateField(
          label: InventoryEditor.purchasedLabel,
          value: _purchased,
          icon: Icons.shopping_bag_outlined,
          onChanged: (d) => setState(() => _purchased = d),
        ),
        DateField(
          label: InventoryEditor.warrantyLabel,
          value: _warranty,
          icon: Icons.verified_user_outlined,
          onChanged: (d) => setState(() => _warranty = d),
        ),
        gap,
        if (item != null && saved != null && picked == null) ...[
          _SavedReceipt(item: item),
          const SizedBox(height: AppSpacing.sm),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: picked == null
              ? OutlinedButton.icon(
                  onPressed: _saving ? null : () => unawaited(_pick()),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: Text(
                    saved == null ? InventoryEditor.attachLabel : InventoryEditor.replaceLabel,
                  ),
                )
              : InputChip(
                  avatar: const Icon(Icons.receipt_long_outlined),
                  label: Text(picked.name),
                  onDeleted: () => setState(() => _receipt = null),
                  deleteButtonTooltipMessage: 'Don’t attach',
                ),
        ),
        if (_receiptError != null)
          Text(_receiptError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        gap,
        TextField(
          controller: _notes,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: InventoryEditor.notesLabel,
            hintText: 'Model and serial number',
          ),
        ),
      ],
    );
  }
}

/// The saved receipt: a preview for images, the file name otherwise.
class _SavedReceipt extends ConsumerWidget {
  const _SavedReceipt({required this.item});

  final InventoryItemRecord item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = const {
      'image/jpeg',
      'image/png',
      'image/gif',
      'image/webp',
    }.contains(item.receiptType);
    final bytes = image ? ref.watch(inventoryReceiptBytesProvider(item.id)).value : null;
    return Row(
      children: [
        if (bytes != null)
          SizedBox.square(
            dimension: AppSizes.attachmentPreview,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                semanticLabel: item.receiptName,
                errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
              ),
            ),
          )
        else
          const Icon(Icons.insert_drive_file_outlined),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(item.receiptName!)),
      ],
    );
  }
}
