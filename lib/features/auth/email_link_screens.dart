import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/features/auth/auth_layout.dart';
import 'package:life_hub/features/auth/password_field.dart';
import 'package:material_ui/material_ui.dart';

/// The server an emailed link belongs to: the web app's own server.
String _serverFor(BuildContext context) =>
    ServerAddress.linkServerUrl(AppScope.read(context).environment, Uri.base);

/// Opened from the "choose your password" email: a new account set up by
/// the server admin, or a forgotten password. The person picks a password
/// that only they know.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.token});

  final String token;

  static const title = 'Choose your password';
  static const explanation =
      'Choose a password that only you know. The server admin never sees it.';
  static const saveLabel = 'Save password';
  static const done = 'Your password is saved. Sign in with your email and new password.';

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _saved = false;
  String? _error;

  @override
  void dispose() {
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final auth = AppScope.read(context);
    final server = _serverFor(context);
    setState(() => _busy = true);
    try {
      await auth.confirmPasswordReset(serverUrl: server, token: widget.token, password: _new.text);
      if (mounted) setState(() => _saved = true);
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_saved) return const _LinkDone(message: ResetPasswordScreen.done);
    return AuthLayout(
      title: ResetPasswordScreen.title,
      children: [
        Text(
          ResetPasswordScreen.explanation,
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
                PasswordField(
                  controller: _new,
                  label: 'New password',
                  helperText: 'At least ${AuthValidators.minPassword} characters.',
                  autofillHints: const [AutofillHints.newPassword],
                  validator: AuthValidators.newPassword,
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
                BusyButton(label: ResetPasswordScreen.saveLabel, busy: _busy, onPressed: _submit),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Opened from the "confirm your new email" email: the person's password
/// confirms the change.
class ConfirmEmailScreen extends StatefulWidget {
  const ConfirmEmailScreen({super.key, required this.token});

  final String token;

  static const title = 'Confirm your new email';
  static const explanation =
      'Enter your password to finish changing the email address you sign in with.';
  static const confirmLabel = 'Confirm email';
  static const done =
      'Your email address is changed. Sign in again with the new address on each device.';

  @override
  State<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
}

class _ConfirmEmailScreenState extends State<ConfirmEmailScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  bool _confirmed = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final auth = AppScope.read(context);
    final server = _serverFor(context);
    setState(() => _busy = true);
    try {
      await auth.confirmEmailChange(
        serverUrl: server,
        token: widget.token,
        password: _password.text,
      );
      if (mounted) setState(() => _confirmed = true);
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_confirmed) return const _LinkDone(message: ConfirmEmailScreen.done);
    return AuthLayout(
      title: ConfirmEmailScreen.title,
      children: [
        Text(
          ConfirmEmailScreen.explanation,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PasswordField(
                controller: _password,
                label: 'Password',
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: AuthValidators.password,
              ),
              const SizedBox(height: AppSpacing.md),
              if (_error != null) ...[FormMessage(_error!), const SizedBox(height: AppSpacing.md)],
              BusyButton(label: ConfirmEmailScreen.confirmLabel, busy: _busy, onPressed: _submit),
            ],
          ),
        ),
      ],
    );
  }
}

/// The page after a link worked: what happened, and a way into the app.
class _LinkDone extends StatelessWidget {
  const _LinkDone({required this.message});

  final String message;

  static const continueLabel = 'Continue';

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: 'All set',
    children: [
      FormMessage(message, isError: false),
      const SizedBox(height: AppSpacing.lg),
      FilledButton(
        onPressed: () => context.go(AuthRoutes.signIn),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTouchTarget)),
        child: const Text(continueLabel),
      ),
    ],
  );
}
