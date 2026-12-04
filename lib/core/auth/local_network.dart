import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android 17+ asks the user before an app may reach devices on the local
/// network. A server at home (or the PC running the debug server) needs
/// that permission; a public https server does not.
abstract interface class LocalNetworkPermission {
  /// True when the app may connect to [serverUrl], asking the user first
  /// if needed.
  Future<bool> ensureAllowedFor(String serverUrl);
}

/// For tests and the web: never needs to ask.
class NoLocalNetworkCheck implements LocalNetworkPermission {
  const NoLocalNetworkCheck();

  @override
  Future<bool> ensureAllowedFor(String serverUrl) async => true;
}

/// Android: asks through the small bridge in MainActivity.kt.
class AndroidLocalNetworkPermission implements LocalNetworkPermission {
  AndroidLocalNetworkPermission([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'com.juarezcloud.lifehub/local_network';
  final MethodChannel _channel;

  /// "notRequired", "granted" or "denied".
  Future<String> status() async =>
      await _channel.invokeMethod<String>('status') ?? 'notRequired';

  @override
  Future<bool> ensureAllowedFor(String serverUrl) async {
    if (!isLocalNetworkAddress(serverUrl)) return true;
    try {
      if (await status() != 'denied') return true;
      return await _channel.invokeMethod<String>('request') != 'denied';
    } on MissingPluginException {
      return true; // not running on Android
    }
  }
}

/// Whether [url] points at a device on the local network: a private IPv4
/// range, a link-local or unique-local IPv6 address, or a .local name.
/// The device's own loopback (127.x) doesn't count.
@visibleForTesting
bool isLocalNetworkAddress(String url) {
  final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
  if (host.isEmpty) return false;
  if (host.endsWith('.local') ||
      host.endsWith('.lan') ||
      host.endsWith('.home.arpa')) {
    return true;
  }
  final parts = host.split('.');
  if (parts.length == 4) {
    final n = parts.map(int.tryParse).toList();
    if (n.every((x) => x != null && x >= 0 && x <= 255)) {
      final a = n[0]!;
      final b = n[1]!;
      return a == 10 ||
          (a == 172 && b >= 16 && b <= 31) ||
          (a == 192 && b == 168) ||
          (a == 169 && b == 254);
    }
  }
  if (host.contains(':')) {
    final h = host.replaceAll('[', '').replaceAll(']', '');
    return h.startsWith('fe8') ||
        h.startsWith('fe9') ||
        h.startsWith('fea') ||
        h.startsWith('feb') ||
        h.startsWith('fc') ||
        h.startsWith('fd');
  }
  return false;
}
