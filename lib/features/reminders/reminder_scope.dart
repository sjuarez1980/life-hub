import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/reminders/reminder_providers.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';
import 'package:life_hub/features/reminders/reminder_service.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the phone's reminders matching the planner: whenever tasks,
/// events or settings change (here or through sync), and every hour, it
/// works the reminders out again and hands the differences to the phone.
/// Deleted and completed items drop out of the plan, so their reminders
/// are cancelled. When the app comes back to the front it checks the
/// permission again (it may have been changed in the phone's settings).
class ReminderScope extends ConsumerStatefulWidget {
  const ReminderScope({super.key, required this.child});

  final Widget child;

  /// How long changes settle before reminders are scheduled again, so a
  /// burst of sync changes schedules once.
  static const settle = Duration(milliseconds: 800);

  @override
  ConsumerState<ReminderScope> createState() => _ReminderScopeState();
}

class _ReminderScopeState extends ConsumerState<ReminderScope> {
  Timer? _debounce;
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(onResume: _resumed);

  @override
  void initState() {
    super.initState();
    _lifecycle; // Start listening.
    // Nothing to keep up where the phone can't schedule (the web).
    if (!ref.read(reminderSchedulerProvider).supported) return;
    ref.listenManual(scheduledRemindersProvider, (_, next) {
      if (next.hasValue) _queue();
    }, fireImmediately: true);
    ref.listenManual(
      plannerSettingsProvider.select((s) => s.value?.privacyMode),
      (_, _) => _queue(),
    );
    ref.listenManual(reminderPermissionProvider, (previous, next) {
      if (next.value == ReminderPermission.granted && previous?.value != next.value) _queue();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _resumed() {
    unawaited(ref.read(reminderPermissionProvider.notifier).refresh());
    _queue();
  }

  void _queue() {
    _debounce?.cancel();
    _debounce = Timer(ReminderScope.settle, _apply);
  }

  void _apply() {
    if (!mounted) return;
    final plan = ref.read(scheduledRemindersProvider).value;
    final settings = ref.read(plannerSettingsProvider).value;
    if (plan == null || settings == null) return;
    unawaited(
      ref.read(reminderServiceProvider).apply(plan, private: settings.privacyMode).catchError((
        Object e,
      ) {
        debugPrint('Reminders not scheduled: $e');
        return const ReminderSyncResult(blocked: true);
      }),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
