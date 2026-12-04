import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Tells the sync controller when the device gets a network connection.
abstract interface class NetworkSignal {
  /// True when a connection appears, false when it goes.
  Stream<bool> get onlineChanges;
}

/// Uses the platform's connectivity events (Android's network callbacks,
/// the browser's online/offline events).
class ConnectivityNetworkSignal implements NetworkSignal {
  ConnectivityNetworkSignal([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<bool> get onlineChanges => _connectivity.onConnectivityChanged
      .map((results) => results.any((r) => r != ConnectivityResult.none))
      .distinct();
}

/// No connectivity events (tests, and device-only mode where it's unused).
class NoNetworkSignal implements NetworkSignal {
  const NoNetworkSignal();

  @override
  Stream<bool> get onlineChanges => const Stream.empty();
}
