/// What the sync indicator in the header shows.
enum SyncPhase {
  /// No server: the planner lives only on this device.
  deviceOnly,

  /// Everything on this device has reached the server.
  synced,

  /// Sending or fetching changes right now.
  syncing,

  /// The server can't be reached; changes wait on the device.
  offline,

  /// Something needs attention (see [SyncStatus.message]); retry is offered.
  error,

  /// No planner is open (signed out).
  idle,
}

class SyncStatus {
  const SyncStatus(this.phase, {this.message, this.pending = 0});

  static const idle = SyncStatus(SyncPhase.idle);
  static const deviceOnly = SyncStatus(SyncPhase.deviceOnly);

  final SyncPhase phase;

  /// Why sync failed, for [SyncPhase.error].
  final String? message;

  /// Changes on this device not yet on the server.
  final int pending;

  @override
  bool operator ==(Object other) =>
      other is SyncStatus &&
      other.phase == phase &&
      other.message == message &&
      other.pending == pending;

  @override
  int get hashCode => Object.hash(phase, message, pending);

  @override
  String toString() => 'SyncStatus($phase, pending: $pending, $message)';
}
