import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/sync/file_store.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/features/household/domain/maintenance_logic.dart';

/// A receipt file picked to attach.
typedef ReceiptFile = ({String name, Uint8List bytes, String? mimeType});

/// Reads and changes home maintenance items, their history and receipts.
/// Reads come only from the local database; changes go through
/// [LocalWriter], so they sync.
class MaintenanceRepository {
  MaintenanceRepository(this._db, this._writer, {FileStore? files})
    : _files = files ?? FileStore(_db, (_, _, _) async => null);

  final AppDatabase _db;
  final LocalWriter _writer;
  final FileStore _files;

  static const receiptsCollection = 'maintenance_receipts';
  static const _fileField = 'file';
  static const maxReceiptBytes = 20 * 1024 * 1024;

  // Items

  /// Every item, by next due day (none last), then name.
  Stream<List<MaintenanceItemRecord>> watchItems() =>
      (_db.select(_db.maintenanceItems)
            ..where((i) => i.deleted.equals(false))
            ..orderBy([
              (i) => OrderingTerm(expression: i.nextDue.isNull()),
              (i) => OrderingTerm.asc(i.nextDue),
              (i) => OrderingTerm.asc(i.name),
              (i) => OrderingTerm.asc(i.id),
            ]))
          .watch();

  Stream<MaintenanceItemRecord?> watchItem(String id) => (_db.select(
    _db.maintenanceItems,
  )..where((i) => i.id.equals(id) & i.deleted.equals(false))).watchSingleOrNull();

  Future<MaintenanceItemRecord?> find(String id) => (_db.select(
    _db.maintenanceItems,
  )..where((i) => i.id.equals(id) & i.deleted.equals(false))).getSingleOrNull();

  /// Adds an item and returns its id. Needs a name and an interval of at
  /// least 1. With a last completed day, the next due day is worked out
  /// from it; otherwise the given next due day (the first one) is kept.
  Future<String> add(MaintenanceItemsCompanion values) {
    final name = values.name.present ? values.name.value.trim() : '';
    if (name.isEmpty) throw ArgumentError('An item needs a name.');
    final count = values.intervalCount.present ? values.intervalCount.value : 1;
    _checkInterval(count);
    final unit = values.intervalUnit.present ? values.intervalUnit.value : IntervalUnit.years;
    final last = values.lastCompleted.present ? values.lastCompleted.value : null;
    return _writer.insert(
      _db.maintenanceItems,
      values.copyWith(
        name: Value(name),
        intervalCount: Value(count),
        intervalUnit: Value(unit),
        nextDue: last == null ? values.nextDue : Value(nextDueAfter(last, count, unit)),
      ),
    );
  }

  /// Changes some fields of an item. When the interval or the last
  /// completed day changes, the next due day is worked out again from the
  /// last completed day (if there is one).
  Future<void> edit(String id, MaintenanceItemsCompanion changes) async {
    final item = await _item(id);
    if (changes.name.present && changes.name.value.trim().isEmpty) {
      throw ArgumentError('An item needs a name.');
    }
    if (changes.intervalCount.present) _checkInterval(changes.intervalCount.value);
    var update = changes.name.present
        ? changes.copyWith(name: Value(changes.name.value.trim()))
        : changes;
    final rescheduled =
        changes.intervalCount.present ||
        changes.intervalUnit.present ||
        changes.lastCompleted.present;
    final last = changes.lastCompleted.present ? changes.lastCompleted.value : item.lastCompleted;
    if (rescheduled && last != null) {
      update = update.copyWith(
        nextDue: Value(
          nextDueAfter(
            last,
            changes.intervalCount.present ? changes.intervalCount.value : item.intervalCount,
            changes.intervalUnit.present ? changes.intervalUnit.value : item.intervalUnit,
          ),
        ),
      );
    }
    await _writer.update(_db.maintenanceItems, id, update);
  }

  /// Deletes an item with its history and receipts.
  Future<void> delete(String id) => _writer.transaction(() async {
    for (final r in await _receiptsOf(id)) {
      await removeReceipt(r.id);
    }
    for (final l in await _logsOf(id)) {
      await _writer.delete(_db.maintenanceLogs, l.id);
    }
    await _writer.delete(_db.maintenanceItems, id);
  });

  /// The starter checklist entries already added (by their key).
  Stream<Set<String>> watchStarterKeys() => watchItems().map(
    (items) => {
      for (final i in items)
        if (i.starterKey != null) i.starterKey!,
    },
  );

  /// Adds the chosen starter checklist entries, skipping any already
  /// added, and returns the new ids. Seasonal ones are first due at the
  /// start of their month; the rest are due [today].
  Future<List<String>> addStarters(Iterable<StarterTask> picked, LocalDate today) =>
      _writer.transaction(() async {
        final have = await watchStarterKeys().first;
        final ids = <String>[];
        for (final s in picked) {
          if (!have.add(s.key)) continue;
          ids.add(
            await add(
              MaintenanceItemsCompanion(
                name: Value(s.name),
                intervalCount: Value(s.count),
                intervalUnit: Value(s.unit),
                nextDue: Value(s.firstDue(today)),
                notes: Value(s.notes),
                starterKey: Value(s.key),
              ),
            ),
          );
        }
        return ids;
      });

  // History

  /// An item's history, newest first.
  Stream<List<MaintenanceLogRecord>> watchLogs(String itemId) =>
      (_db.select(_db.maintenanceLogs)
            ..where((l) => l.itemId.equals(itemId) & l.deleted.equals(false))
            ..orderBy([
              (l) => OrderingTerm.desc(l.date),
              (l) => OrderingTerm.desc(l.clientUpdated),
              (l) => OrderingTerm.desc(l.id),
            ]))
          .watch();

  /// Records that the item was done on [date]: adds a history entry (with
  /// its receipt, if any) and, unless a later completion is already
  /// recorded, moves the last completed day to [date] and the next due day
  /// one interval after it. Returns the entry's id.
  Future<String> markDone(
    String itemId, {
    required LocalDate date,
    int? costCents,
    String? notes,
    ReceiptFile? receipt,
  }) async {
    if (costCents != null && costCents < 0) throw ArgumentError('A cost can’t be negative.');
    if (receipt != null) _checkReceipt(receipt.bytes);
    return _writer.transaction(() async {
      final item = await _item(itemId);
      final note = notes?.trim();
      final logId = await _writer.insert(
        _db.maintenanceLogs,
        MaintenanceLogsCompanion(
          itemId: Value(itemId),
          date: Value(date),
          costCents: Value(costCents),
          notes: Value(note == null || note.isEmpty ? null : note),
        ),
      );
      final last = item.lastCompleted;
      if (last == null || !date.isBefore(last)) {
        await _writer.update(
          _db.maintenanceItems,
          itemId,
          MaintenanceItemsCompanion(
            lastCompleted: Value(date),
            nextDue: Value(nextDueAfter(date, item.intervalCount, item.intervalUnit)),
          ),
        );
      }
      if (receipt != null) await addReceipt(itemId, receipt, logId: logId);
      return logId;
    });
  }

  /// Deletes a history entry and its receipt. When it was the latest
  /// completion, the dates go back to the latest one left; with none left
  /// they stay as they are.
  Future<void> deleteLog(String logId) => _writer.transaction(() async {
    final log = await (_db.select(
      _db.maintenanceLogs,
    )..where((l) => l.id.equals(logId) & l.deleted.equals(false))).getSingleOrNull();
    if (log == null) return;
    for (final r in await _receiptsOf(log.itemId)) {
      if (r.logId == logId) await removeReceipt(r.id);
    }
    await _writer.delete(_db.maintenanceLogs, logId);
    final item = await find(log.itemId);
    if (item == null || item.lastCompleted != log.date) return;
    final rest = await _logsOf(log.itemId);
    if (rest.isEmpty) return;
    final latest = rest.map((l) => l.date).reduce((a, b) => a.isAfter(b) ? a : b);
    if (latest == item.lastCompleted) return;
    await _writer.update(
      _db.maintenanceItems,
      item.id,
      MaintenanceItemsCompanion(
        lastCompleted: Value(latest),
        nextDue: Value(nextDueAfter(latest, item.intervalCount, item.intervalUnit)),
      ),
    );
  });

  // Receipts

  /// An item's receipts, newest first.
  Stream<List<MaintenanceReceiptRecord>> watchReceipts(String itemId) =>
      (_db.select(_db.maintenanceReceipts)
            ..where((r) => r.itemId.equals(itemId) & r.deleted.equals(false))
            ..orderBy([(r) => OrderingTerm.desc(r.clientUpdated), (r) => OrderingTerm.desc(r.id)]))
          .watch();

  /// Adds a receipt for an item (and the history entry [logId]), kept on
  /// this device at once and uploaded as a protected file when the device
  /// syncs. Up to 20 MB.
  Future<String> addReceipt(String itemId, ReceiptFile receipt, {String? logId}) async {
    _checkReceipt(receipt.bytes);
    final clean = receipt.name.trim().isEmpty ? 'receipt' : receipt.name.trim();
    return _writer.transaction(() async {
      final id = await _writer.insert(
        _db.maintenanceReceipts,
        MaintenanceReceiptsCompanion(
          itemId: Value(itemId),
          logId: Value(logId),
          name: Value(clean.length > 255 ? clean.substring(0, 255) : clean),
          mimeType: Value(receipt.mimeType),
          size: Value(receipt.bytes.length),
        ),
      );
      await _writer.attachFile(
        _db.maintenanceReceipts,
        id,
        field: _fileField,
        fileName: clean,
        bytes: receipt.bytes,
      );
      await _files.keep(receiptsCollection, id, _fileField, receipt.bytes);
      return id;
    });
  }

  Future<void> removeReceipt(String id) async {
    await _writer.delete(_db.maintenanceReceipts, id);
    await _files.forget(receiptsCollection, id);
  }

  /// The receipt's bytes (kept here, or downloaded once); null when they
  /// can't be fetched right now.
  Future<Uint8List?> receiptBytes(MaintenanceReceiptRecord receipt) =>
      _files.read(receiptsCollection, receipt.id, _fileField, receipt.file);

  // Helpers

  Future<List<MaintenanceLogRecord>> _logsOf(String itemId) => (_db.select(
    _db.maintenanceLogs,
  )..where((l) => l.itemId.equals(itemId) & l.deleted.equals(false))).get();

  Future<List<MaintenanceReceiptRecord>> _receiptsOf(String itemId) => (_db.select(
    _db.maintenanceReceipts,
  )..where((r) => r.itemId.equals(itemId) & r.deleted.equals(false))).get();

  Future<MaintenanceItemRecord> _item(String id) async {
    final item = await find(id);
    if (item == null) throw StateError('No maintenance item $id.');
    return item;
  }

  static void _checkInterval(int count) {
    if (count < 1 || count > 1000) throw ArgumentError('The interval must be 1 to 1000.');
  }

  static void _checkReceipt(Uint8List bytes) {
    if (bytes.isEmpty) throw ArgumentError('The receipt is empty.');
    if (bytes.length > maxReceiptBytes) throw ArgumentError('Receipts can be up to 20 MB.');
  }
}
