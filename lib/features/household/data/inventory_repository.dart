import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';

/// A receipt file picked to attach.
typedef InventoryReceipt = ({String name, Uint8List bytes, String? mimeType});

/// Reads and changes the home inventory and its receipts. Reads come only
/// from the local database; changes go through [LocalWriter], so they
/// sync.
class InventoryRepository {
  InventoryRepository(this._db, this._writer, {FileStore? files})
    : _files = files ?? FileStore(_db, (_, _, _) async => null);

  final AppDatabase _db;
  final LocalWriter _writer;
  final FileStore _files;

  static const collection = 'inventory_items';
  static const _fileField = 'receipt';
  static const maxReceiptBytes = 20 * 1024 * 1024;

  /// Every item, by location (none last), then name.
  Stream<List<InventoryItemRecord>> watchItems() =>
      (_db.select(_db.inventoryItems)
            ..where((i) => i.deleted.equals(false))
            ..orderBy([
              (i) => OrderingTerm(expression: i.location.isNull()),
              (i) => OrderingTerm.asc(i.location),
              (i) => OrderingTerm.asc(i.name),
              (i) => OrderingTerm.asc(i.id),
            ]))
          .watch();

  Future<InventoryItemRecord?> find(String id) => (_db.select(
    _db.inventoryItems,
  )..where((i) => i.id.equals(id) & i.deleted.equals(false))).getSingleOrNull();

  /// Adds an item and returns its id. Needs a name; no negative price or
  /// quantity.
  Future<String> add(InventoryItemsCompanion values) =>
      _writer.insert(_db.inventoryItems, _check(values, adding: true));

  /// Changes some fields of an item.
  Future<void> edit(String id, InventoryItemsCompanion changes) =>
      _writer.update(_db.inventoryItems, id, _check(changes, adding: false));

  /// Deletes an item; its receipt goes with it.
  Future<void> delete(String id) async {
    await _writer.delete(_db.inventoryItems, id);
    await _files.forget(collection, id);
  }

  /// Attaches (or replaces) the item's receipt: kept on this device at
  /// once and uploaded as a protected file when the device syncs. Up to
  /// 20 MB.
  Future<void> attachReceipt(String id, InventoryReceipt receipt) async {
    if (receipt.bytes.isEmpty) throw ArgumentError('The receipt is empty.');
    if (receipt.bytes.length > maxReceiptBytes) {
      throw ArgumentError('Receipts can be up to 20 MB.');
    }
    final name = receipt.name.trim().isEmpty ? 'receipt' : receipt.name.trim();
    await _writer.transaction(() async {
      await _writer.update(
        _db.inventoryItems,
        id,
        InventoryItemsCompanion(
          receiptName: Value(name.length > 255 ? name.substring(0, 255) : name),
          receiptType: Value(receipt.mimeType),
        ),
      );
      await _writer.attachFile(
        _db.inventoryItems,
        id,
        field: _fileField,
        fileName: name,
        bytes: receipt.bytes,
      );
      await _files.keep(collection, id, _fileField, receipt.bytes);
    });
  }

  /// The receipt's bytes (kept here, or downloaded once); null when there
  /// is none or it can't be fetched right now.
  Future<Uint8List?> receiptBytes(InventoryItemRecord item) => item.receiptName == null
      ? Future.value()
      : _files.read(collection, item.id, _fileField, item.receipt);

  static InventoryItemsCompanion _check(InventoryItemsCompanion v, {required bool adding}) {
    var out = v;
    if (v.name.present || adding) {
      final name = v.name.present ? v.name.value.trim() : '';
      if (name.isEmpty) throw ArgumentError('An item needs a name.');
      out = out.copyWith(name: Value(name));
    }
    if (v.priceCents.present && (v.priceCents.value ?? 0) < 0) {
      throw ArgumentError('A price can’t be negative.');
    }
    if (v.quantity.present && (v.quantity.value ?? 0) < 0) {
      throw ArgumentError('A quantity can’t be negative.');
    }
    return out;
  }
}
