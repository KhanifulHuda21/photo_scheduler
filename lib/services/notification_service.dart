import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _notifKey = 'notif_enabled';

  /// =========================
  /// INIT
  /// =========================
  static Future<void> init() async {
    tz.initializeTimeZones();

    const androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings);

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

  /// =========================
  /// ENABLE / DISABLE
  /// =========================
  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notifKey) ?? true;
  }

  static Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifKey, value);
  }

  /// =========================
  /// SCHEDULE BOOKING REMINDER
  /// =========================
  static Future<void> scheduleBookingReminder({
    required String bookingId,
    required String clientName,
    required DateTime eventDate,
  }) async {
    if (!await isEnabled()) return;

    final now = DateTime.now();

    // H-1
    final hMinus1 = eventDate.subtract(const Duration(days: 1));
    if (hMinus1.isAfter(now)) {
      await _plugin.zonedSchedule(
        bookingId.hashCode,
        'Pemotretan Besok 📸',
        'Besok jadwal pemotretan dengan $clientName',
        tz.TZDateTime.from(hMinus1, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'booking_reminder',
            'Booking Reminder',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }

    // Hari-H
    if (eventDate.isAfter(now)) {
      await _plugin.zonedSchedule(
        bookingId.hashCode + 1,
        'Hari Ini Pemotretan 🎉',
        'Hari ini pemotretan dengan $clientName',
        tz.TZDateTime.from(eventDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'booking_today',
            'Booking Today',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// =========================
  /// SHOW NOW (DEBUG)
  /// =========================
  static Future<void> showNow({
    required String title,
    required String body,
  }) async {
    if (!await isEnabled()) return;

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'instant_notif',
          'Instant Notification',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }
}
