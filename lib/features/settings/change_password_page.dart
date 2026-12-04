import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/features/auth/auth_layout.dart';
import 'package:life_hub/features/auth/password_field.dart';
import 'package:material_ui/material_ui.dart';

/// Settings > Account > Change password. Needs the current password; the
/// server then signs the account out everywhere else.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  static const done =
      'Password changed. Your other devices have been signed out.';

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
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
    setState(() => _busy = true);
    try {
      await AppScope.read(context).changePassword(
        currentPassword: _current.text,
        newPassword: _new.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(ChangePasswordPage.done)),
      );
      context.go(AuthRoutes.account);
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Change password',
      onBack: () => context.go(AuthRoutes.account),
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PasswordField(
                  controller: _current,
                  label: 'Current password',
                  validator: AuthValidators.password,
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  controller: _new,
                  label: 'New password',
                  helperText:
                      'At least ${AuthValidators.minPassword} characters.',
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) =>
                      AuthValidators.newPassword(v, current: _current.text),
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
                Text(
                  'Your other phones, tablets and browsers will be signed '
                  'out and need the new password.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                if (_error != null) ...[
                  FormMessage(_error!),
                  const SizedBox(height: AppSpacing.md),
                ],
                BusyButton(
                  label: 'Change password',
                  busy: _busy,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
