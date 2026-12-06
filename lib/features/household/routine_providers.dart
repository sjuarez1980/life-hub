import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/household/data/inventory_repository.dart';
import 'package:life_hub/features/household/data/routine_repository.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';

final routineRepositoryProvider = Provider<RoutineRepository>(
  (ref) => RoutineRepository(ref.watch(appDatabaseProvider), ref.watch(localWriterProvider)),
);

/// Every routine, in order.
final routinesProvider = StreamProvider.autoDispose<List<RoutineRecord>>(
  (ref) => ref.watch(routineRepositoryProvider).watchRoutines(),
);

/// Every day any routine was done.
final routineCompletionsProvider = StreamProvider.autoDispose<List<RoutineCompletionRecord>>(
  (ref) => ref.watch(routineRepositoryProvider).watchCompletions(),
);

/// The days each routine was done, by routine id.
final routineDoneDaysProvider = Provider.autoDispose<Map<String, Set<LocalDate>>>((ref) {
  final out = <String, Set<LocalDate>>{};
  for (final c
      in ref.watch(routineCompletionsProvider).value ?? const <RoutineCompletionRecord>[]) {
    out.putIfAbsent(c.routineId, () => {}).add(c.date);
  }
  return out;
});

/// The routines the Daily page shows on [day]: due, or done that day.
final routinesForDayProvider = Provider.autoDispose.family<List<RoutineForDay>, LocalDate>(
  (ref, day) => routinesForDay(
    ref.watch(routinesProvider).value ?? const [],
    ref.watch(routineCompletionsProvider).value ?? const [],
    day,
  ),
);

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
    files: ref.watch(fileStoreProvider),
  ),
);

/// Whether the inventory is turned on in Settings.
final showInventoryProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(plannerSettingsProvider).value?.showInventory ?? false,
);

/// Every inventory item.
final inventoryItemsProvider = StreamProvider.autoDispose<List<InventoryItemRecord>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchItems(),
);

/// An item's receipt bytes, by item id; null when there is none or it
/// can't be fetched right now.
final inventoryReceiptBytesProvider = FutureProvider.autoDispose.family<Uint8List?, String>((
  ref,
  id,
) async {
  final item = await ref.read(inventoryRepositoryProvider).find(id);
  return item == null ? null : ref.read(inventoryRepositoryProvider).receiptBytes(item);
});
