/// The signed-in account, as far as the app needs to know it.
class Account {
  const Account({
    required this.id,
    required this.email,
    required this.name,
    required this.serverUrl,
  });

  /// The PocketBase user id; becomes `owner` on every record.
  final String id;
  final String email;
  final String name;
  final String serverUrl;

  /// The name to greet the user with, falling back to their email.
  String get displayName => name.trim().isEmpty ? email : name.trim();

  /// The first word of the account's name ("Steve" for "Steve Juarez"), or
  /// null when the account has no name.
  String? get firstName {
    final trimmed = name.trim();
    return trimmed.isEmpty ? null : trimmed.split(RegExp(r'\s+')).first;
  }
}

/// Where the app stands with sign-in. The router sends each state to its
/// screen.
sealed class AuthState {
  const AuthState();

  /// The id that stands in for `owner` on new records, or null while there
  /// is no planner open.
  String? get ownerId => null;
}

/// First launch, or after signing out: choose how to use the app.
final class ChoosingMode extends AuthState {
  const ChoosingMode();
}

/// Using the app with no account; nothing ever leaves the device.
final class DeviceOnly extends AuthState {
  const DeviceOnly(this.profileId);

  /// A local profile id in PocketBase's id format, standing in for owner.
  final String profileId;

  @override
  String get ownerId => profileId;
}

/// Server mode, with a session.
final class SignedIn extends AuthState {
  const SignedIn(this.account);

  final Account account;

  @override
  String get ownerId => account.id;
}

/// Server mode, signed in with a temporary password that must be replaced
/// before anything else.
final class PasswordChangeRequired extends AuthState {
  const PasswordChangeRequired(this.account);

  final Account account;
}

/// Server mode, but the session ended (expired, or revoked elsewhere, for
/// example by a password change on another device). Local data is kept so
/// the same person can sign back in.
final class SessionEnded extends AuthState {
  const SessionEnded({this.message, this.email});

  /// Why the session ended, shown on the sign-in screen.
  final String? message;

  /// The account's email, to fill in on the sign-in screen.
  final String? email;
}
