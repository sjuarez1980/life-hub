import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/features/auth/auth_layout.dart';
import 'package:life_hub/features/auth/password_field.dart';
import 'package:material_ui/material_ui.dart';

/// Asks the server to email a password-reset link. The link opens a page on
/// the server where the person picks a new password; nobody else ever sees
/// it.
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({
    super.key,
    required this.auth,
    required this.serverUrl,
    this.initialEmail = '',
  });

  final AuthController auth;
  final String serverUrl;
  final String initialEmail;

  static String sentMessage(String email) =>
      'If $email has an account on this server, a link to reset the password '
      'is on its way. Open it to choose a new password, then sign in.';

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim();
    try {
      await widget.auth.requestPasswordReset(
        serverUrl: widget.serverUrl,
        email: email,
      );
      if (mounted) setState(() => _sentTo = email);
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentTo = _sentTo;
    return AlertDialog(
      title: const Text('Reset your password'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.readableWidth),
        child: sentTo != null
            ? FormMessage(ForgotPasswordDialog.sentMessage(sentTo), isError: false)
            : Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Enter your account's email. The server will send a "
                      'link to choose a new password.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      validator: AuthValidators.email,
                      onFieldSubmitted: (_) => _send(),
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      FormMessage(_error!),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(sentTo != null ? 'Done' : 'Cancel'),
        ),
        if (sentTo == null)
          FilledButton(
            onPressed: _busy ? null : _send,
            child: const Text('Send link'),
          ),
      ],
    );
  }
}
