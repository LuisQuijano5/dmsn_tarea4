import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();
    
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(settings: settings);
  }

  static Future<void> showOrderNotification(int orderNo, String status) async { 
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'order_channel',
      'Order Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notificationsPlugin.show(
      id: orderNo,
      title: 'Order Update',
      body: 'Order #$orderNo is now $status',
      notificationDetails: details,
    );
  }

  static Future<void> scheduleReminder(int orderNo, DateTime deliveryDate) async {
    final tz.TZDateTime scheduledDate = tz.TZDateTime.from(
      deliveryDate.subtract(const Duration(days: 2)),
      //DateTime.now().add(const Duration(seconds: 10)),
      tz.local,
    );

    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'reminder_channel',
      'Order Reminders',
      importance: Importance.max,
      priority: Priority.high,
    );

    await _notificationsPlugin.zonedSchedule(
      id: orderNo + 1000, 
      title: 'Upcoming Order Reminder',
      body: 'Order #$orderNo is due soon',
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle
    );
  }

  static Future<void> cancelReminder(int orderNo) async {
    await _notificationsPlugin.cancel(id: orderNo + 1000);
  }
}