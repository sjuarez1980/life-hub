import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/features/auth/auth_layout.dart';
import 'package:life_hub/features/auth/password_field.dart';
import 'package:material_ui/material_ui.dart';

/// Settings > Account > Change email. The server emails a confirmation link
/// to the new address; the email changes once it is opened.
class ChangeEmailPage extends StatefulWidget {
  const ChangeEmailPage({super.key});

  static String sentMessage(String email) =>
      "We've sent a confirmation link to $email. Your email changes when "
      'you open it. After that, sign in with the new address.';

  @override
  State<ChangeEmailPage> createState() => _ChangeEmailPageState();
}

class _ChangeEmailPageState extends State<ChangeEmailPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _sentTo = null;
    });
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final email = _email.text.trim();
    try {
      await AppScope.read(context).requestEmailChange(
        password: _password.text,
        newEmail: email,
      );
      if (mounted) {
        setState(() => _sentTo = email);
        _password.clear();
      }
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentTo = _sentTo;
    return SubPage(
      title: 'Change email',
      onBack: () => context.go(AuthRoutes.account),
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final error = AuthValidators.email(v);
                  if (error != null) return error;
                  final state = AppScope.read(context).state;
                  final current = state is SignedIn ? state.account.email : '';
                  return v!.trim().toLowerCase() == current.toLowerCase()
                      ? 'That is already your email.'
                      : null;
                },
                decoration: const InputDecoration(labelText: 'New email'),
              ),
              const SizedBox(height: AppSpacing.md),
              PasswordField(
                controller: _password,
                label: 'Current password',
                validator: AuthValidators.password,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_error != null) ...[
                FormMessage(_error!),
                const SizedBox(height: AppSpacing.md),
              ],
              if (sentTo != null) ...[
                FormMessage(ChangeEmailPage.sentMessage(sentTo), isError: false),
                const SizedBox(height: AppSpacing.md),
              ],
              BusyButton(
                label: 'Send confirmation link',
                busy: _busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
