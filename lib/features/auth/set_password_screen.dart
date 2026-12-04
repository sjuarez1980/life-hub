import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/features/auth/auth_layout.dart';
import 'package:life_hub/features/auth/password_field.dart';
import 'package:life_hub/features/auth/sign_out_flow.dart';
import 'package:material_ui/material_ui.dart';

/// Shown after signing in with a temporary password set by the server
/// admin: choose your own before going any further.
class SetPasswordScreen extends StatefulWidget {
  const SetPasswordScreen({super.key});

  static const explanation =
      'Your account was set up with a temporary password. Choose a new one '
      'that only you know. The server admin never sees it.';

  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final auth = AppScope.read(context);
    setState(() => _busy = true);
    try {
      await auth.replaceTemporaryPassword(
        newPassword: _new.text,
        currentPassword: auth.knowsTemporaryPassword ? null : _current.text,
      );
      // The router moves on once the password is replaced.
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final askCurrent = !auth.knowsTemporaryPassword;

    return AuthLayout(
      title: 'Your password',
      children: [
        Text(
          SetPasswordScreen.explanation,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (askCurrent) ...[
                  PasswordField(
                    controller: _current,
                    label: 'Temporary password',
                    validator: AuthValidators.password,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                PasswordField(
                  controller: _new,
                  label: 'New password',
                  helperText:
                      'At least ${AuthValidators.minPassword} characters.',
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) => AuthValidators.newPassword(
                    v,
                    current: askCurrent ? _current.text : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  controller: _confirm,
                  label: 'Confirm new password',
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) => AuthValidators.confirm(v, _new.text),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_error != null) ...[
                  FormMessage(_error!),
                  const SizedBox(height: AppSpacing.md),
                ],
                BusyButton(
                  label: 'Save password',
                  busy: _busy,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: _busy ? null : () => signOutWithWarning(context, auth),
          child: const Text('Sign out'),
        ),
      ],
    );
  }
}
