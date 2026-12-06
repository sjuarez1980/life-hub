import 'package:flutter/foundation.dart';

/// Facts about this build that decide which server choices to offer.
class AppEnvironment {
  const AppEnvironment({
    required this.isWeb,
    required this.isDebug,
    this.releaseServerUrl = '',
  });

  /// The real build: platform and mode from Flutter, server from
  /// `--dart-define=SERVER_URL=https://...`.
  static const AppEnvironment current = AppEnvironment(
    isWeb: kIsWeb,
    isDebug: kDebugMode,
    releaseServerUrl: String.fromEnvironment('SERVER_URL'),
  );

  final bool isWeb;
  final bool isDebug;
  final String releaseServerUrl;

  /// Device-only mode needs storage that survives; a browser's can be wiped
  /// by clearing site data, so the web version always uses a server.
  bool get allowsDeviceOnly => !isWeb;
}

/// Where a debug build looks for the local server.
enum DebugTarget {
  /// The Android emulator reaches the PC as 10.0.2.2.
  emulator,

  /// A real phone reaches the PC by its address on the home network.
  lan,
}

/// Server addresses: defaults per build and checking what people type.
abstract final class ServerAddress {
  static const int localPort = 8090;
  static const String emulatorUrl = 'http://10.0.2.2:$localPort';
  static const String browserUrl = 'http://127.0.0.1:$localPort';

  /// The server an emailed link page talks to. A release web app is served
  /// by the server itself, so that is the page's own origin ([page]);
  /// otherwise the build's default server.
  static String linkServerUrl(AppEnvironment env, Uri page) {
    if (env.isWeb && !env.isDebug) return page.origin;
    return defaultUrl(env) ?? page.origin;
  }

  /// The server a build uses unless "Advanced" says otherwise, or null when
  /// a release build has no SERVER_URL (the address must be typed in).
  static String? defaultUrl(
    AppEnvironment env, {
    DebugTarget target = DebugTarget.emulator,
    String? lanHost,
  }) {
    if (!env.isDebug) {
      return env.releaseServerUrl.isEmpty
          ? null
          : normalize(env.releaseServerUrl, requireHttps: false);
    }
    if (env.isWeb) return browserUrl;
    return switch (target) {
      DebugTarget.emulator => emulatorUrl,
      DebugTarget.lan => lanUrl(lanHost ?? ''),
    };
  }

  /// `http://<host>:8090` for a LAN address such as 192.168.1.20, or null.
  static String? lanUrl(String host) {
    final trimmed = host.trim();
    if (trimmed.isEmpty) return null;
    final withPort = trimmed.contains(':') ? trimmed : '$trimmed:$localPort';
    return normalize('http://$withPort', requireHttps: false);
  }

  /// Cleans up a typed server address: adds https:// when there is no
  /// scheme, drops a trailing slash. Returns null when it isn't a usable
  /// address, or isn't https when [requireHttps] (release builds).
  static String? normalize(String input, {required bool requireHttps}) {
    var text = input.trim();
    if (text.isEmpty) return null;
    if (!text.contains('://')) text = 'https://$text';
    final uri = Uri.tryParse(text);
    if (uri == null ||
        uri.host.isEmpty ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    if (requireHttps && uri.scheme != 'https') return null;
    var result = uri.toString();
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  /// The host (and port) shown to people, e.g. `planner.example.com`.
  static String display(String url) {
    final uri = Uri.parse(url);
    return uri.hasPort &&
            !((uri.scheme == 'https' && uri.port == 443) ||
                (uri.scheme == 'http' && uri.port == 80))
        ? '${uri.host}:${uri.port}'
        : uri.host;
  }
}
