import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:life_hub/features/reminders/domain/reminder_planner.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Android reminders through flutter_local_notifications.
class LocalNotificationScheduler implements ReminderScheduler {
  LocalNotificationScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<AndroidFlutterLocalNotificationsPlugin?>? _ready;

  static const _askedKey = 'reminders.permission_asked';
  static const _channel = AndroidNotificationDetails(
    'reminders',
    'Reminders',
    channelDescription: 'Task, event and planning reminders',
    importance: Importance.high,
    priority: Priority.high,
  );

  /// The Android side of the plugin, set up once; null when it isn't
  /// available (then reminders show only in the reminder center).
  Future<AndroidFlutterLocalNotificationsPlugin?> _android() => _ready ??= () async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return null;
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      return android;
    } on Object catch (e) {
      debugPrint('Notifications unavailable: $e');
      return null;
    }
  }();

  Future<SharedPreferencesWithCache> _prefs() => SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {_askedKey}),
  );

  @override
  bool get supported => true;

  @override
  Future<ReminderPermission> permission() async {
    final android = await _android();
    if (android == null) return ReminderPermission.unsupported;
    if (await android.areNotificationsEnabled() ?? false) return ReminderPermission.granted;
    final asked = (await _prefs()).getBool(_askedKey) ?? false;
    return asked ? ReminderPermission.denied : ReminderPermission.notAsked;
  }

  @override
  Future<ReminderPermission> requestPermission() async {
    final android = await _android();
    if (android == null) return ReminderPermission.unsupported;
    await (await _prefs()).setBool(_askedKey, true);
    final allowed = await android.requestNotificationsPermission() ?? false;
    if (!allowed) return ReminderPermission.denied;
    if (!(await android.canScheduleExactNotifications() ?? false)) {
      await android.requestExactAlarmsPermission();
    }
    return ReminderPermission.granted;
  }

  @override
  Future<void> markAsked() async => (await _prefs()).setBool(_askedKey, true);

  @override
  Future<bool> canScheduleExact() async =>
      await (await _android())?.canScheduleExactNotifications() ?? false;

  @override
  Future<void> requestExact() async => (await _android())?.requestExactAlarmsPermission();

  @override
  Future<List<ScheduledReminder>> pending() async {
    await _android();
    return [
      for (final p in await _plugin.pendingNotificationRequests()) (id: p.id, signature: p.payload),
    ];
  }

  @override
  Future<void> schedule(
    PlannedReminder reminder, {
    required bool private,
    required bool exact,
  }) async {
    final android = await _android();
    if (android == null) return;
    await android.zonedSchedule(
      id: reminder.id,
      title: private ? 'Reminder' : reminder.title,
      body: private ? 'Open The Life Hub to see it.' : reminder.body,
      scheduledDate: reminder.at,
      payload: reminderSignature(reminder, private: private, exact: exact),
      notificationDetails: AndroidNotificationDetails(
        _channel.channelId,
        _channel.channelName,
        channelDescription: _channel.channelDescription,
        importance: _channel.importance,
        priority: _channel.priority,
        // Privacy mode: the lock screen shows only that there is one.
        visibility: private ? NotificationVisibility.secret : NotificationVisibility.private,
      ),
      scheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await (await _android())?.cancel(id: id);
  }
}
