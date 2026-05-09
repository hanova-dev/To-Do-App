// lib/services/notification_service.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../data/models/task_model.dart' as models;
import '../data/models/notification_settings_model.dart';

/// Central service for scheduling and cancelling task notifications.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Daily digest notification ID (fixed).
  static const int _dailyDigestId = 999999;

  // ── Init ─────────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
  }

  /// Request notification permissions (Android 13+).
  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  // ── Notification tap handler ─────────────────────────────────────────────

  void _onNotificationTap(NotificationResponse response) {
    // payload = task ID — navigation handled via global navigator key
    // The app's router will handle deep linking to the task.
  }

  // ── Schedule task notifications ──────────────────────────────────────────

  /// Schedules up to 4 notifications for a task based on its deadline.
  /// Returns list of notification IDs that were scheduled.
  Future<List<int>> scheduleTaskNotifications(
    models.TaskModel task,
    NotificationSettings settings,
  ) async {
    if (!settings.enabled || task.deadline == null) return [];

    final deadline = task.deadline!;
    final now = DateTime.now();
    final ids = <int>[];

    // Generate stable ID base from task ID hash
    final idBase = task.id.hashCode.abs() % 100000 * 10;

    final reminders = <(Duration offset, int idOffset, String title, String body)>[];

    if (settings.style == NotificationStyle.full) {
      // 1 day before
      reminders.add((
        const Duration(days: 1),
        1,
        'Tomorrow: ${task.title}',
        '${task.title} is due tomorrow — don\'t forget!',
      ));
      // 2 hours before
      reminders.add((
        const Duration(hours: 2),
        2,
        '${task.title} — 2 hours left',
        '${task.title} is due in 2 hours — stay on track!',
      ));
      // 15 minutes before
      reminders.add((
        const Duration(minutes: 15),
        3,
        'Almost time! ${task.title}',
        '${task.title} is due soon — get ready!',
      ));
    }

    // At exact due time (always, for both styles)
    reminders.add((
      Duration.zero,
      4,
      'Time\'s up! ${task.title}',
      'Time\'s up for ${task.title} — mark it done or reschedule?',
    ));

    for (final (offset, idOffset, title, body) in reminders) {
      final scheduledTime = deadline.subtract(offset);
      if (scheduledTime.isBefore(now)) continue;

      // Skip if in quiet hours
      if (settings.isQuietHour(scheduledTime)) continue;

      final id = idBase + idOffset;
      await _scheduleNotification(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledTime,
        payload: task.id,
      );
      ids.add(id);
    }

    return ids;
  }

  /// Cancels all notifications associated with a task.
  Future<void> cancelTaskNotifications(List<int> notificationIds) async {
    for (final id in notificationIds) {
      await _plugin.cancel(id);
    }
  }

  /// Schedules the daily overdue digest at 9:00 AM.
  Future<void> scheduleDailyOverdueDigest(NotificationSettings settings) async {
    if (!settings.enabled) return;

    await _plugin.cancel(_dailyDigestId);

    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, 9, 0);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    if (settings.isQuietHour(scheduledTime)) return;

    await _scheduleNotification(
      id: _dailyDigestId,
      title: 'Daily Task Check-In',
      body: 'You have overdue tasks waiting — tap to review.',
      scheduledDate: scheduledTime,
      payload: 'overdue_digest',
      repeat: true,
    );
  }

  // ── Internal helpers ──────────────────────────────────────────────────────

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    bool repeat = false,
  }) async {
    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

    final androidDetails = AndroidNotificationDetails(
      'todo_reminders',
      'Task Reminders',
      channelDescription: 'Notifications for task deadlines',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: const BigTextStyleInformation(''),
      color: const Color(0xFFC9A84C),
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    if (repeat) {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } else {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    }
  }
}
