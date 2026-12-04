import 'package:life_hub/core/sync/sync_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Makes the app-wide [SyncController] (and through it the local database
/// and writer) available to every screen.
class SyncScope extends InheritedNotifier<SyncController> {
  const SyncScope({
    super.key,
    required SyncController sync,
    required super.child,
  }) : super(notifier: sync);

  /// The controller, rebuilding the caller when the sync status changes.
  static SyncController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SyncScope>()!.notifier!;

  /// The controller, without rebuilding (for repositories and handlers).
  static SyncController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SyncScope>()!.notifier!;
}
