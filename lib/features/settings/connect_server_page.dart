import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/shell/settings_scaffold.dart';
import 'package:life_hub/app/sync_scope.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/core/sync/connect_controller.dart';
import 'package:life_hub/features/auth/auth_layout.dart';
import 'package:life_hub/features/auth/password_field.dart';
import 'package:material_ui/material_ui.dart';

/// Settings › Connect to a server: moves a device-only planner to the
/// person's own server, then syncs it from then on.
class ConnectServerPage extends StatefulWidget {
  const ConnectServerPage({super.key});

  static const title = 'Connect to a server';
  static const intro =
      'Sign in to your server to sync this planner to your other devices. '
      'Everything saved on this phone comes with you.';
  static const mergeQuestion =
      'This account already has a planner on the server. Merge this '
      "phone's planner into it? Nothing is deleted on either side.";
  static const mergeLabel = 'Merge';
  static const keepLabel = 'Cancel and stay on this phone';
  static const resumeLabel = 'Continue';
  static const doneMessage = 'Connected. Your planner now syncs with your server.';
  static const keepOpen =
      "Keep the app open until it's done. If it's interrupted, it carries on "
      'next time without sending anything twice.';

  static String progress(int done, int total) =>
      total == 0 ? 'Getting ready…' : 'Uploading $done of $total';

  @override
  State<ConnectServerPage> createState() => _ConnectServerPageState();
}

class _ConnectServerPageState extends State<ConnectServerPage> {
  final _form = GlobalKey<FormState>();
  final _server = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;
  ConnectController? _connect;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final connect = SyncScope.read(context).connect;
    if (_connect != connect) {
      _connect?.removeListener(_changed);
      _connect = connect..addListener(_changed);
      final auth = AppScope.read(context);
      _server.text =
          auth.prefs.serverUrl ?? ServerAddress.defaultUrl(auth.environment) ?? '';
      _email.text = auth.prefs.lastEmail ?? '';
    }
  }

  @override
  void dispose() {
    _connect?.removeListener(_changed);
    for (final c in [_server, _email, _password, _newPassword, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (_connect?.step == ConnectStep.done) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text(ConnectServerPage.doneMessage)),
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthFailure catch (failure) {
      _error = failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    final env = AppScope.read(context).environment;
    final url = ServerAddress.normalize(_server.text, requireHttps: !env.isDebug)!;
    await _run(
      () => _connect!.signIn(
        serverUrl: url,
        email: _email.text,
        password: _password.text,
      ),
    );
    _password.clear();
  }

  Future<void> _setPassword() async {
    if (!_form.currentState!.validate()) return;
    await _run(() => _connect!.setNewPassword(_newPassword.text));
  }

  @override
  Widget build(BuildContext context) {
    final connect = SyncScope.of(context).connect;
    final moving = connect.inProgress;
    return SubPage(
      title: ConnectServerPage.title,
      // While the planner is moving there's nowhere to go back to.
      onBack: moving ? () {} : () => context.go(AuthRoutes.settings),
      children: [
        if (connect.message != null) ...[
          FormMessage(connect.message!),
          const SizedBox(height: AppSpacing.md),
        ],
        if (_error != null) ...[
          FormMessage(_error!),
          const SizedBox(height: AppSpacing.md),
        ],
        ...switch (connect.step) {
          ConnectStep.signIn => _signInForm(context),
          ConnectStep.newPassword => _newPasswordForm(context),
          ConnectStep.checking => [const _Working('Checking your account…')],
          ConnectStep.askMerge => _mergeQuestion(connect),
          ConnectStep.uploading => _uploading(context, connect),
          ConnectStep.paused => [
            BusyButton(
              label: ConnectServerPage.resumeLabel,
              busy: _busy,
              onPressed: () => _run(connect.resume),
            ),
          ],
          ConnectStep.done => [const Text(ConnectServerPage.doneMessage)],
        },
      ],
    );
  }

  List<Widget> _signInForm(BuildContext context) {
    final env = AppScope.read(context).environment;
    return [
      const Text(ConnectServerPage.intro),
      const SizedBox(height: AppSpacing.md),
      Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _server,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: 'Server address',
                  hintText: env.isDebug
                      ? 'http://192.168.1.20:8090'
                      : 'https://planner.example.com',
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) return 'Enter your server address.';
                  return ServerAddress.normalize(value!, requireHttps: !env.isDebug) ==
                          null
                      ? (env.isDebug
                            ? "That isn't a server address."
                            : 'Use a secure address that starts with https://.')
                      : null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'Email'),
                validator: AuthValidators.email,
              ),
              const SizedBox(height: AppSpacing.sm),
              PasswordField(
                controller: _password,
                label: 'Password',
                validator: AuthValidators.password,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _signIn(),
              ),
              const SizedBox(height: AppSpacing.lg),
              BusyButton(label: 'Sign in and connect', busy: _busy, onPressed: _signIn),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _newPasswordForm(BuildContext context) => [
    const Text(
      'Your account was set up with a temporary password. Choose a new one '
      'that only you know. The server admin never sees it.',
    ),
    const SizedBox(height: AppSpacing.md),
    Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PasswordField(
            controller: _newPassword,
            label: 'New password',
            autofillHints: const [AutofillHints.newPassword],
            helperText: 'At least 8 characters',
            validator: (v) => AuthValidators.newPassword(v),
          ),
          const SizedBox(height: AppSpacing.sm),
          PasswordField(
            controller: _confirm,
            label: 'Confirm new password',
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            validator: (v) => AuthValidators.confirm(v, _newPassword.text),
            onSubmitted: (_) => _setPassword(),
          ),
          const SizedBox(height: AppSpacing.lg),
          BusyButton(label: 'Save password', busy: _busy, onPressed: _setPassword),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: _busy ? null : () => _run(_connect!.cancel),
            child: const Text(ConnectServerPage.keepLabel),
          ),
        ],
      ),
    ),
  ];

  List<Widget> _mergeQuestion(ConnectController connect) => [
    const Text(ConnectServerPage.mergeQuestion),
    const SizedBox(height: AppSpacing.lg),
    BusyButton(
      label: ConnectServerPage.mergeLabel,
      busy: _busy,
      onPressed: () => _run(connect.merge),
    ),
    const SizedBox(height: AppSpacing.sm),
    TextButton(
      onPressed: _busy ? null : () => _run(connect.cancel),
      child: const Text(ConnectServerPage.keepLabel),
    ),
  ];

  List<Widget> _uploading(BuildContext context, ConnectController connect) {
    final total = connect.total;
    return [
      Text(
        ConnectServerPage.progress(connect.done, total),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: AppSpacing.sm),
      LinearProgressIndicator(value: total == 0 ? null : connect.done / total),
      const SizedBox(height: AppSpacing.md),
      const Text(ConnectServerPage.keepOpen),
    ];
  }
}

class _Working extends StatelessWidget {
  const _Working(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox.square(
        dimension: AppSizes.icon,
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Text(label)),
    ],
  );
}
