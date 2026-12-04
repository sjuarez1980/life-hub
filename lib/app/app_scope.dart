import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Makes the app-wide [AuthController] available to every screen.
class AppScope extends InheritedNotifier<AuthController> {
  const AppScope({
    super.key,
    required AuthController auth,
    required super.child,
  }) : super(notifier: auth);

  /// The controller, rebuilding the caller when the sign-in state changes.
  static AuthController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// The controller, without rebuilding (for button handlers).
  static AuthController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
