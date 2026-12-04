import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Words for the sign-out warning, shared with tests.
abstract final class SignOutText {
  static const title = 'Sign out?';
  static const confirm = 'Sign out';
  static const confirmAnyway = 'Sign out anyway';
  static const allSynced =
      'Signing out removes your planner from this device. Everything that has '
      "synced stays on your server, and you'll see it again when you sign "
      'back in.';

  static String unsynced(int count) =>
      '${count == 1 ? '1 change' : '$count changes'} on this device '
      "${count == 1 ? "hasn't" : "haven't"} reached your server yet. "
      'Signing out now deletes ${count == 1 ? 'it' : 'them'} for good.';
}

/// Asks before signing out, warning about changes that haven't synced, then
/// signs out (which clears this device's copy of the planner).
Future<void> signOutWithWarning(BuildContext context, AuthController auth) async {
  final count = await auth.unsyncedChangeCount();
  if (!context.mounted) return;
  final ok = await _ask(
    context,
    message: count > 0 ? SignOutText.unsynced(count) : SignOutText.allSynced,
    confirm: count > 0 ? SignOutText.confirmAnyway : SignOutText.confirm,
  );
  if (ok) await auth.signOut();
}

/// Before signing in as a different account: true when there is nothing
/// unsynced to lose, or the person agrees to lose it.
Future<bool> confirmDiscardUnsynced(
  BuildContext context,
  AuthController auth,
) async {
  final count = await auth.unsyncedChangeCount();
  if (count == 0 || !context.mounted) return count == 0;
  return _ask(
    context,
    title: 'Use a different account?',
    message: SignOutText.unsynced(count),
    confirm: 'Continue anyway',
  );
}

Future<bool> _ask(
  BuildContext context, {
  required String message,
  required String confirm,
  String title = SignOutText.title,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
