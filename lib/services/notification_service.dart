
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static WebFlutterLocalNotificationsPlugin? get _webNotifications {
    return _notifications
        .resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin>();
  }

  static Future<void> initialize() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Manila'));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings: settings);

    if (!kIsWeb) {
      await _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  static Future<bool> requestWebPermission() async {
    if (!kIsWeb) return true;

    final webPlugin = _webNotifications;

    if (webPlugin == null) return false;

    if (webPlugin.permissionStatus ==
        WebNotificationPermission.granted) {
      return true;
    }

    await webPlugin.requestNotificationsPermission();

    return webPlugin.permissionStatus ==
        WebNotificationPermission.granted;
  }

  static Future<void> showWebReminder({
    required int id,
    required String taskTitle,
    required String message,
  }) async {
    if (!kIsWeb) return;

    final webPlugin = _webNotifications;

    if (webPlugin == null ||
        webPlugin.permissionStatus !=
            WebNotificationPermission.granted) {
      return;
    }

    await webPlugin.show(
      id: id,
      title: 'Docket: $taskTitle',
      body: message,
    );
  }

  static Future<void> scheduleTaskReminders({
    required int taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) async {
    if (kIsWeb) return;

    final dayBeforeId = taskId * 2;
    final deadlineDayId = (taskId * 2) + 1;

    await cancelTaskReminders(taskId);

    final dayBefore = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day - 1,
      5,
    );

    final deadlineDay = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
      5,
    );

    await _scheduleReminder(
      id: dayBeforeId,
      taskTitle: taskTitle,
      reminderDate: dayBefore,
      message: 'Your task is due tomorrow.',
    );

    await _scheduleReminder(
      id: deadlineDayId,
      taskTitle: taskTitle,
      reminderDate: deadlineDay,
      message: 'Your task is due today!',
    );
  }

  static Future<void> _scheduleReminder({
    required int id,
    required String taskTitle,
    required DateTime reminderDate,
    required String message,
  }) async {
    final scheduledDate = tz.TZDateTime.from(
      reminderDate,
      tz.local,
    );

    if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      return;
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'docket_deadline_channel',
      'Deadline Reminders',
      channelDescription:
          'Reminders for upcoming Docket task deadlines',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.zonedSchedule(
      id: id,
      title: 'Docket: $taskTitle',
      body: message,
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode:
          AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancelTaskReminders(int taskId) async {
    await _notifications.cancel(id: taskId * 2);
    await _notifications.cancel(id: (taskId * 2) + 1);
  }
}
