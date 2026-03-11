import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Initialize timezone data
    tz.initializeTimeZones();

    // CRITICAL: Set the actual local timezone location
    try {
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      print('⏰ Timezone set to: $timeZoneName');
    } catch (e) {
      print('❌ Error setting local location: $e');
      // Fallback: Set to UTC if local fails so the service still initializes
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // Android initialization settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions (especially for Android 13+)
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
    // Android 12+ exact alarm permission
    try {
      if (await Permission.scheduleExactAlarm.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }
    } catch (e) {
      print('Exact alarm permission request error: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to calendar or specific order
    print('Notification tapped: ${response.payload}');
    // You can use Get.to() to navigate to a specific screen
  }

  tz.TZDateTime _getSafeScheduledDate(DateTime target, int hour, int minute) {
    return tz.TZDateTime(
      tz.local,
      target.year,
      target.month,
      target.day,
      hour,
      minute,
    );
  }

  Future<void> _safeZonedSchedule(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    NotificationDetails notificationDetails, {
    required String payload,
  }) async {
    final tzNow = tz.TZDateTime.now(tz.local);

    // If the scheduled time is already in the past (e.g. Start Date was this morning,
    // but user created the order in the afternoon), just show the notification IMMEDIATELY!
    // This avoids confusing the user and prevents Android from delaying inexact background alarms.
    if (scheduledDate.isBefore(tzNow)) {
      print('🚀 $title time was in the past! Showing immediate alert.');
      try {
        await _notifications.show(id, title, body, notificationDetails,
            payload: payload);
      } catch (e) {
        print('❌ Failed to show immediate notification: $e');
      }
      return;
    }

    try {
      // First try exact alarm, this will throw an exception if permission is denied/revoked
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } catch (e) {
      print('❌ Failed to schedule EXACT alarm: $e. Falling back to INEXACT.');
      // Fallback to inexact alarm which doesn't require the strict exact alarm permission
      try {
        await _notifications.zonedSchedule(
          id,
          title,
          body,
          scheduledDate,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: payload,
        );
      } catch (e2) {
        print('❌ Failed to schedule INEXACT alarm too: $e2');
      }
    }
  }

  /// Schedule a notification for seeding/start date
  Future<void> scheduleStartDateReminder({
    required int orderId,
    required String plantName,
    required DateTime startDate,
    required int quantity,
  }) async {
    final notificationDate = startDate.subtract(const Duration(days: 1));
    final scheduledDate = _getSafeScheduledDate(notificationDate, 6, 0); // 6 AM

    await _safeZonedSchedule(
      orderId, // Unique ID for each order
      '🌱 Seeding Tomorrow!',
      'Start growing $plantName (Qty: $quantity) tomorrow!',
      scheduledDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'seeding_reminders',
          'Seeding Reminders',
          channelDescription: 'Notifications for plant seeding start dates',
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_launcher',
          color: Color(0xFF2E8B57),
          playSound: false,
          enableVibration: false,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: false,
        ),
      ),
      payload: 'order_$orderId',
    );

    print(
      '✅ Start Date Notification scheduled for $plantName on $scheduledDate',
    );
  }

  /// Schedule notification for supply date
  Future<void> scheduleSupplyDateReminder({
    required int orderId,
    required String plantName,
    required DateTime supplyDate,
    required int quantity,
  }) async {
    final notificationDate = supplyDate.subtract(const Duration(days: 1));
    final scheduledDate = _getSafeScheduledDate(notificationDate, 6, 0); // 6 AM

    await _safeZonedSchedule(
      orderId + 20000, // Different ID
      '📦 Supply Date Tomorrow!',
      'Supply $plantName (Qty: $quantity) tomorrow!',
      scheduledDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'supply_reminders',
          'Supply Reminders',
          channelDescription: 'Notifications for order supply dates',
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_launcher',
          color: Color(0xFF2E8B57),
          playSound: false,
          enableVibration: false,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: false,
        ),
      ),
      payload: 'supply_$orderId',
    );
    print(
      '✅ Supply Date Notification scheduled for $plantName on $scheduledDate',
    );
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int orderId) async {
    await _notifications.cancel(orderId);
    await _notifications.cancel(orderId + 20000); // Supply date
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Show immediate notification (for testing)
  Future<void> showImmediateNotification({
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      0,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'immediate',
          'Immediate Notifications',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFF2E8B57),
          playSound: false,
          enableVibration: false,
        ),
        iOS: DarwinNotificationDetails(
          presentSound: false,
        ),
      ),
    );
  }
}
