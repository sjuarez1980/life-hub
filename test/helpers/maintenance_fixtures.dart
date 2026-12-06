import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';

/// A maintenance item for tests; its id comes from [name].
MaintenanceItemRecord item(
  String name, {
  LocalDate? next,
  LocalDate? last,
  int count = 1,
  IntervalUnit unit = IntervalUnit.months,
  bool deleted = false,
}) => MaintenanceItemRecord(
  id: 'item${name.padRight(11, 'x').substring(0, 11).toLowerCase().replaceAll(' ', 'x')}',
  owner: 'user00000000001',
  deleted: deleted,
  clientUpdated: DateTime.utc(2026, 12, 6),
  syncState: SyncState.synced,
  name: name,
  intervalCount: count,
  intervalUnit: unit,
  lastCompleted: last,
  nextDue: next,
);
