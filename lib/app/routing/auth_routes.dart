import 'package:life_hub/core/auth/auth_state.dart';

/// Paths outside the app shell, and where each sign-in state may go.
abstract final class AuthRoutes {
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const setPassword = '/set-password';

  static const settings = '/settings';
  static const account = '/settings/account';
  static const changePassword = '/settings/account/password';
  static const changeEmail = '/settings/account/email';
  static const connectServer = '/settings/connect';

  static const _entry = {welcome, signIn, setPassword};

  static String signInPath({String? from}) => _withFrom(signIn, from);
  static String welcomePath({String? from}) => _withFrom(welcome, from);

  static String _withFrom(String path, String? from) {
    final safe = safeFrom(from);
    return safe == null
        ? path
        : Uri(path: path, queryParameters: {'from': safe}).toString();
  }

  /// Accepts only an in-app page path, never another site or an entry page.
  static String? safeFrom(String? from) {
    if (from == null || !from.startsWith('/') || from.startsWith('//')) {
      return null;
    }
    final path = Uri.tryParse(from)?.path;
    if (path == null || path == '/' || _entry.contains(path)) return null;
    return from;
  }

  /// Where [state] must go instead of [uri], or null to stay.
  ///
  /// - First launch (or after signing out): the welcome screen.
  /// - A server session that ended: the sign-in screen.
  /// - A temporary password: the "choose your password" screen.
  /// - Signed in or device-only: into the app.
  /// - A device-only planner moving to a server ([connecting]): the connect
  ///   screen, until it has moved.
  static String? redirect(AuthState state, Uri uri, {bool connecting = false}) {
    final path = uri.path;
    final from = _entry.contains(path)
        ? uri.queryParameters['from']
        : uri.toString();

    switch (state) {
      case ChoosingMode():
        return path == welcome || path == signIn ? null : welcomePath(from: from);
      case SessionEnded():
        return path == signIn ? null : signInPath(from: from);
      case PasswordChangeRequired():
        return path == setPassword ? null : setPassword;
      case DeviceOnly():
        if (connecting) return path == connectServer ? null : connectServer;
        if (_entry.contains(path)) return safeFrom(from) ?? '/';
        if (path.startsWith(account)) return settings;
        return null;
      case SignedIn():
        if (_entry.contains(path)) return safeFrom(from) ?? '/';
        if (path == connectServer) return settings;
        return null;
    }
  }
}
