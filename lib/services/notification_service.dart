import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz; // Sirf ye chahiye

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // 1. Timezone initialize karein
    tz.initializeTimeZones();

    // 2. Local location set karein (Isse 'tz.local' undefined nahi rahega)
    tz.setLocalLocation(tz.getLocation("Asia/Kolkata"));
    // Android Initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    // Permission mango (Android 13+ ke liye)
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
    if (await Permission.scheduleExactAlarm.isDenied) {
      // Agar nahi hai, toh user ko settings mein bhejo
      // Kyunki Android iska direct popup nahi dikhata, settings page khulwa deta hai
      await Permission.scheduleExactAlarm.request();
    }

    await _notificationsPlugin.initialize(settings: initializationSettings);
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

    // ✅ Sabhi arguments ke saath unka naam specify kiya hai
    _notificationsPlugin.show(
      id: DateTime.now()
          .millisecond, // 'id' named parameter hai aur required hai
      title: title, // positional ki jagah named 'title'
      body: body, // positional ki jagah named 'body'
      notificationDetails:
          noticeDetail, // positional ki jagah named 'notificationDetails'
    );
  }

  // LocalNotificationService class ke andar ye function daal do
  static void showDelayedNotification(
    String title,
    String body, {
    Duration duration = const Duration(seconds: 10),
  }) async {
    // 10 second ka delay set karne ke liye

    AndroidNotificationDetails androidDetail = AndroidNotificationDetails(
      'timer_channel',
      'Timer Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    NotificationDetails noticeDetail = NotificationDetails(
      android: androidDetail,
    );

    // 10 second wait karne ke liye Future.delayed use karenge
    // Kyunki hum local notification use kar rahe hain bina heavy scheduling ke
    Future.delayed(duration, () {
      _notificationsPlugin.show(
        id: 2,
        title: title,
        body: body,
        notificationDetails: noticeDetail,
      );
    });
  }

  // 👉 Ye wala function App Kill hone ke baad bhi chalega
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

    // 2. zonedSchedule ko named parameters ke saath call karo
    await _notificationsPlugin.zonedSchedule(
      id: 0, // 'id' required hai
      title: title, // 'title' named hai
      body: body, // 'body' named hai
      scheduledDate: tz.TZDateTime.now(
        tz.local,
      ).add(duration), // 'scheduledDate' required hai

      notificationDetails: noticeDetail, // 'notificationDetails' required hai
      // In dono parameters ko bhi named likhna zaruri hai
      // uiLocalNotificationDateInterpretation:
      //     UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}
