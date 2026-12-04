import 'package:material_ui/material_ui.dart';

/// A password box with a show/hide button.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.autofillHints = const [AutofillHints.password],
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.helperText,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final Iterable<String> autofillHints;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final String? helperText;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      enableSuggestions: false,
      autocorrect: false,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Show password' : 'Hide password',
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}

/// Checks for the sign-in and password forms. Each returns an error message,
/// or null when the value is fine.
abstract final class AuthValidators {
  /// PocketBase's limits for passwords.
  static const int minPassword = 8;
  static const int maxPassword = 71;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your email.';
    if (!_email.hasMatch(text)) return "That doesn't look like an email address.";
    return null;
  }

  static String? password(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password.' : null;

  static String? newPassword(String? value, {String? current}) {
    final text = value ?? '';
    if (text.isEmpty) return 'Choose a new password.';
    if (text.length < minPassword) {
      return 'Use at least $minPassword characters.';
    }
    if (text.length > maxPassword) {
      return 'Use at most $maxPassword characters.';
    }
    if (current != null && current.isNotEmpty && text == current) {
      return 'Choose a password different from the current one.';
    }
    return null;
  }

  static String? confirm(String? value, String newPassword) =>
      (value ?? '') == newPassword ? null : "The passwords don't match.";
}
