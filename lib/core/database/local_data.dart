/// The parts of the local database that sign-in and sign-out need.
///
/// The Drift database (Step 0.6) implements this; until then
/// [NoLocalDataYet] stands in.
abstract interface class LocalData {
  /// Changes made on this device that haven't reached the server yet.
  Future<int> unsyncedChangeCount();

  /// Deletes every record and pending change on this device.
  Future<void> clearAll();
}

/// Stand-in until the local database exists: there is nothing to sync or
/// clear.
class NoLocalDataYet implements LocalData {
  const NoLocalDataYet();

  @override
  Future<int> unsyncedChangeCount() async => 0;

  @override
  Future<void> clearAll() async {}
}
