import 'package:go_router/go_router.dart';
import 'package:life_hub/app/app_scope.dart';
import 'package:life_hub/app/routing/auth_routes.dart';
import 'package:life_hub/app/theme/app_spacing.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/auth_state.dart';
import 'package:life_hub/core/auth/server_address.dart';
import 'package:life_hub/features/auth/auth_layout.dart';
import 'package:life_hub/features/auth/forgot_password_dialog.dart';
import 'package:life_hub/features/auth/password_field.dart';
import 'package:life_hub/features/auth/sign_out_flow.dart';
import 'package:material_ui/material_ui.dart';

/// Sign in to your own server. There is no sign-up: the server admin
/// creates accounts.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.from});

  /// Where to go after signing in.
  final String? from;

  static const adminNote =
      'Accounts are created by the server admin. There is no sign-up here.';
  static const advancedLabel = 'Advanced: use a different server';

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _lanHost = TextEditingController();
  final _customUrl = TextEditingController();

  late AuthController _auth;
  late AppEnvironment _env;
  DebugTarget _target = DebugTarget.emulator;
  bool _advanced = false;
  bool _busy = false;
  String? _error;
  bool _initialized = false;

  /// A release build with no SERVER_URL must have the address typed in.
  bool get _mustTypeServer =>
      !_env.isDebug && _env.releaseServerUrl.trim().isEmpty;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _auth = AppScope.read(context);
    _env = _auth.environment;
    final prefs = _auth.prefs;
    final state = _auth.state;
    _email.text = (state is SessionEnded ? state.email : null) ?? prefs.lastEmail ?? '';
    _lanHost.text = prefs.lanHost ?? '';

    // Start from the server used last time.
    final saved = prefs.serverUrl;
    if (_mustTypeServer) {
      _advanced = true;
      _customUrl.text = saved ?? '';
    } else if (saved != null) {
      if (_env.isDebug && !_env.isWeb && saved == ServerAddress.emulatorUrl) {
        _target = DebugTarget.emulator;
      } else if (_env.isDebug &&
          !_env.isWeb &&
          saved == ServerAddress.lanUrl(_lanHost.text)) {
        _target = DebugTarget.lan;
      } else if (saved != ServerAddress.defaultUrl(_env)) {
        _advanced = true;
        _customUrl.text = saved;
      }
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _lanHost.dispose();
    _customUrl.dispose();
    super.dispose();
  }

  String? _serverUrl() => _advanced
      ? ServerAddress.normalize(_customUrl.text, requireHttps: !_env.isDebug)
      : ServerAddress.defaultUrl(_env, target: _target, lanHost: _lanHost.text);

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final url = _serverUrl();
    if (url == null) return; // the server field shows why
    final state = _auth.state;

    // Signing in as someone else deletes this device's copy of the old
    // account's planner, so warn about changes that haven't synced.
    if (state is SessionEnded &&
        state.email != null &&
        state.email!.toLowerCase() != _email.text.trim().toLowerCase()) {
      final ok = await confirmDiscardUnsynced(context, _auth);
      if (!ok || !mounted) return;
    }

    setState(() => _busy = true);
    try {
      if (_target == DebugTarget.lan && !_advanced) {
        await _auth.prefs.setLanHost(_lanHost.text.trim());
      }
      await _auth.signIn(
        serverUrl: url,
        email: _email.text,
        password: _password.text,
      );
      // The router moves on by itself once signed in.
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final url = _serverUrl();
    if (url == null) {
      setState(() => _error = 'Choose your server first, then try again.');
      _form.currentState?.validate();
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (_) => ForgotPasswordDialog(
        auth: _auth,
        serverUrl: url,
        initialEmail: _email.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final state = auth.state;
    final textTheme = Theme.of(context).textTheme;
    final planner = PlannerColors.of(context);
    final ended = state is SessionEnded ? state : null;

    return AuthLayout(
      title: 'Sign in',
      children: [
        if (ended?.message != null) ...[
          FormMessage(ended!.message!),
          const SizedBox(height: AppSpacing.md),
        ],
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  validator: AuthValidators.email,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  controller: _password,
                  label: 'Password',
                  validator: AuthValidators.password,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: _busy ? null : _forgotPassword,
                    child: const Text('Forgot password?'),
                  ),
                ),
                _ServerSection(
                  env: _env,
                  advanced: _advanced,
                  mustType: _mustTypeServer,
                  target: _target,
                  lanHost: _lanHost,
                  customUrl: _customUrl,
                  onTarget: (t) => setState(() => _target = t),
                  onAdvanced: () => setState(() => _advanced = !_advanced),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_error != null) ...[
                  FormMessage(_error!),
                  const SizedBox(height: AppSpacing.md),
                ],
                BusyButton(label: 'Sign in', busy: _busy, onPressed: _submit),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          SignInScreen.adminNote,
          style: textTheme.bodySmall?.copyWith(color: planner.mutedText),
          textAlign: TextAlign.center,
        ),
        if (state is ChoosingMode && _env.allowsDeviceOnly)
          TextButton(
            onPressed: () => context.go(AuthRoutes.welcomePath(from: widget.from)),
            child: const Text('Back'),
          ),
        if (state is SessionEnded)
          TextButton(
            onPressed: _busy ? null : () => signOutWithWarning(context, _auth),
            child: const Text('Sign out of this device instead'),
          ),
      ],
    );
  }
}

/// Which server to sign in to: the build's default, debug-only choices for
/// the emulator or a phone on Wi-Fi, or any address under "Advanced".
class _ServerSection extends StatelessWidget {
  const _ServerSection({
    required this.env,
    required this.advanced,
    required this.mustType,
    required this.target,
    required this.lanHost,
    required this.customUrl,
    required this.onTarget,
    required this.onAdvanced,
  });

  final AppEnvironment env;
  final bool advanced;
  final bool mustType;
  final DebugTarget target;
  final TextEditingController lanHost;
  final TextEditingController customUrl;
  final ValueChanged<DebugTarget> onTarget;
  final VoidCallback onAdvanced;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final planner = PlannerColors.of(context);
    final muted = textTheme.bodySmall?.copyWith(color: planner.mutedText);
    final children = <Widget>[];

    if (advanced) {
      children.add(
        TextFormField(
          controller: customUrl,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Server address',
            hintText: env.isDebug
                ? 'http://192.168.1.20:8090'
                : 'https://planner.example.com',
          ),
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return 'Enter your server address.';
            }
            return ServerAddress.normalize(value!, requireHttps: !env.isDebug) ==
                    null
                ? (env.isDebug
                      ? "That isn't a server address."
                      : 'Use a secure address that starts with https://.')
                : null;
          },
        ),
      );
    } else if (env.isDebug && !env.isWeb) {
      children
        ..add(Text('Local server (debug build)', style: muted))
        ..add(const SizedBox(height: AppSpacing.xs))
        ..add(
          SegmentedButton<DebugTarget>(
            segments: const [
              ButtonSegment(
                value: DebugTarget.emulator,
                label: Text('Emulator'),
                icon: Icon(Icons.computer_outlined),
              ),
              ButtonSegment(
                value: DebugTarget.lan,
                label: Text('Phone on Wi-Fi'),
                icon: Icon(Icons.wifi),
              ),
            ],
            selected: {target},
            onSelectionChanged: (s) => onTarget(s.first),
          ),
        );
      if (target == DebugTarget.lan) {
        children
          ..add(const SizedBox(height: AppSpacing.sm))
          ..add(
            TextFormField(
              controller: lanHost,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: "Your PC's address on your network",
                hintText: '192.168.1.20',
                helperText: 'Port 8090 is added for you.',
              ),
              validator: (value) => ServerAddress.lanUrl(value ?? '') == null
                  ? "Enter your PC's address, like 192.168.1.20."
                  : null,
            ),
          );
      } else {
        children.add(Text(ServerAddress.emulatorUrl, style: muted));
      }
    } else {
      final url = ServerAddress.defaultUrl(env);
      if (url != null) {
        children.add(Text('Server: ${ServerAddress.display(url)}', style: muted));
      }
    }

    if (!mustType) {
      children.add(
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: onAdvanced,
            // Line the link's text up with the fields above it.
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: Text(
              advanced ? 'Use the usual server' : SignInScreen.advancedLabel,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
