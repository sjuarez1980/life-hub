import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/household/data/maintenance_repository.dart';

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>(
  (ref) => MaintenanceRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
    files: ref.watch(fileStoreProvider),
  ),
);

/// Every maintenance item, by next due day.
final maintenanceItemsProvider = StreamProvider.autoDispose<List<MaintenanceItemRecord>>(
  (ref) => ref.watch(maintenanceRepositoryProvider).watchItems(),
);

final maintenanceItemProvider = StreamProvider.autoDispose.family<MaintenanceItemRecord?, String>(
  (ref, id) => ref.watch(maintenanceRepositoryProvider).watchItem(id),
);

/// An item's history, newest first.
final maintenanceLogsProvider = StreamProvider.autoDispose
    .family<List<MaintenanceLogRecord>, String>(
      (ref, id) => ref.watch(maintenanceRepositoryProvider).watchLogs(id),
    );

/// An item's receipts, newest first.
final maintenanceReceiptsProvider = StreamProvider.autoDispose
    .family<List<MaintenanceReceiptRecord>, String>(
      (ref, id) => ref.watch(maintenanceRepositoryProvider).watchReceipts(id),
    );

/// The starter checklist entries already added.
final starterKeysProvider = StreamProvider.autoDispose<Set<String>>(
  (ref) => ref.watch(maintenanceRepositoryProvider).watchStarterKeys(),
);

/// A receipt's bytes, by receipt id (kept on this device or downloaded
/// once); null when they can't be fetched right now.
final receiptBytesProvider = FutureProvider.autoDispose.family<Uint8List?, String>((ref, id) async {
  final repo = ref.read(maintenanceRepositoryProvider);
  final db = ref.read(appDatabaseProvider);
  final receipt = await (db.select(
    db.maintenanceReceipts,
  )..where((r) => r.id.equals(id))).getSingleOrNull();
  return receipt == null ? null : repo.receiptBytes(receipt);
});
