import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static void permissonHandler() async {
    // 1. Android 13+ ke liye POST_NOTIFICATIONS check aur request
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    // 2. Exact Alarm permission (Scheduled notifications ke liye)
    // Note: Android iska popup nahi dikhata, settings khulwa deta hai
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
  }

  static Future<void> init() async {
    try {
      /// setting the time zones
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation("Asia/Kolkata"));

      /// calling the permission handler
      permissonHandler();

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings(
            '@mipmap/launcher_icon',
          ); // '@mipmap/' mat lagana

      const InitializationSettings initializationSettings =
          InitializationSettings(android: initializationSettingsAndroid);

      // Initializing plugin
      await _notificationsPlugin.initialize(settings: initializationSettings);

      log("Notification Initialized Successfully!");
    } catch (e) {
      // Agar koi error aata hai (jaise icon missing), toh app freeze nahi hogi
      log("Notification Init Error (Ignored for safety): $e");
    }
  }

  static void showInstantNotification(String title, String body) {
    const AndroidNotificationDetails androidDetail = AndroidNotificationDetails(
      'my_app_channel',
      'My App Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails noticeDetail = NotificationDetails(
      android: androidDetail,
    );

    _notificationsPlugin.show(
      id: DateTime.now().millisecond,
      title: title,
      body: body,
      notificationDetails: noticeDetail,
    );
  }

  static void scheduleNotification(
    String title,
    String body, {
    Duration duration = const Duration(seconds: 10),
  }) async {
    const NotificationDetails noticeDetail = NotificationDetails(
      android: AndroidNotificationDetails(
        'scheduled_channel',
        'Scheduled Notifications',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    await _notificationsPlugin.zonedSchedule(
      id: 0,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.now(tz.local).add(duration),
      notificationDetails: noticeDetail,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}
