import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';

String _id(String prefix, String name) =>
    '$prefix${name.padRight(15 - prefix.length, 'x').substring(0, 15 - prefix.length).toLowerCase().replaceAll(' ', 'x')}';

/// A routine for tests; its id comes from [name].
RoutineRecord routine(
  String name, {
  RoutineFrequency frequency = RoutineFrequency.daily,
  List<int> days = const [],
  int? dayOfMonth,
  List<String> seasons = const [],
  String? area,
  String? personId,
  bool deleted = false,
}) => RoutineRecord(
  id: _id('rt', name),
  owner: 'user00000000001',
  deleted: deleted,
  clientUpdated: DateTime.utc(2026, 12, 6),
  syncState: SyncState.synced,
  name: name,
  area: area,
  frequency: frequency,
  days: days,
  dayOfMonth: dayOfMonth,
  seasons: seasons,
  personId: personId,
  sortOrder: 0,
);

/// [r] done on [day].
RoutineCompletionRecord doneOn(RoutineRecord r, LocalDate day, {bool deleted = false}) =>
    RoutineCompletionRecord(
      id: _id('dn', '${r.name}$day'),
      owner: 'user00000000001',
      deleted: deleted,
      clientUpdated: DateTime.utc(2026, 12, 6),
      syncState: SyncState.synced,
      routineId: r.id,
      date: day,
    );

/// An inventory item for tests; its id comes from [name].
InventoryItemRecord owned(
  String name, {
  LocalDate? warrantyEnd,
  String? location,
  int? priceCents,
  int? quantity,
  bool deleted = false,
}) => InventoryItemRecord(
  id: _id('iv', name),
  owner: 'user00000000001',
  deleted: deleted,
  clientUpdated: DateTime.utc(2026, 12, 6),
  syncState: SyncState.synced,
  name: name,
  location: location,
  priceCents: priceCents,
  quantity: quantity,
  warrantyEnd: warrantyEnd,
  receipt: '',
);
