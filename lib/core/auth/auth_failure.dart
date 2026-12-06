import 'package:pocketbase/pocketbase.dart';

/// What went wrong, in words for the person using the app.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  static const unreachable =
      "Can't reach the server. Check the address, your connection, and that "
      'the server is running.';
  static const wrongCredentials =
      "That email and password don't match an account on this server.";
  static const wrongCurrentPassword = "Your current password isn't right.";
  static const localNetworkDenied =
      'This server is on your local network, so The Life Hub needs your '
      'permission to reach it. Allow "local network" access for The Life Hub '
      "in your phone's Settings, then try again.";
  static const linkExpired =
      'This link has expired or was already used. Ask for a new one from the '
      'sign-in screen ("Forgot password?") or in Settings.';
  static const tooManyAttempts =
      'Too many attempts. Wait a minute, then try again.';

  /// Turns a PocketBase error into an [AuthFailure].
  ///
  /// [badRequest] is the message for a 400 with no field details (for
  /// sign-in, a wrong email or password).
  factory AuthFailure.from(Object error, {String? badRequest}) {
    if (error is AuthFailure) return error;
    if (error is! ClientException) {
      return const AuthFailure('Something went wrong. Please try again.');
    }
    if (error.statusCode == 0) return const AuthFailure(unreachable);
    if (error.statusCode == 429) return const AuthFailure(tooManyAttempts);
    if (error.statusCode == 400) {
      final fields = _fieldErrors(error);
      if (fields.containsKey('token')) return const AuthFailure(linkExpired);
      if (fields.containsKey('oldPassword')) {
        return const AuthFailure(wrongCurrentPassword);
      }
      final first = fields.values.firstOrNull;
      if (first != null) return AuthFailure(first);
      return AuthFailure(
        badRequest ?? "The server couldn't accept that. Please check and try again.",
      );
    }
    if (error.statusCode == 401 || error.statusCode == 403) {
      return const AuthFailure('Your session has ended. Please sign in again.');
    }
    return AuthFailure(
      'The server had a problem (error ${error.statusCode}). Please try again.',
    );
  }

  /// Field name -> the server's message, from a PocketBase 400 response.
  static Map<String, String> _fieldErrors(ClientException error) {
    final data = error.response['data'];
    if (data is! Map) return const {};
    final result = <String, String>{};
    data.forEach((key, value) {
      if (value is Map && value['message'] is String) {
        result['$key'] = value['message'] as String;
      }
    });
    return result;
  }

  @override
  String toString() => 'AuthFailure($message)';
}
