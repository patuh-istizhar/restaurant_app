import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

import '../data/services/api_service.dart';
import 'platform_utils.dart';

class NotificationHelper {
  static const _channelId = 'daily_reminder';
  static const _channelName = 'Daily Reminder';
  static const _channelDescription =
      'Daily reminder for restaurant recommendations';
  static const _workManagerTask = 'daily_reminder_task';

  static final FlutterLocalNotificationsPlugin
  _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {},
    );

    await _requestPermissions();

    if (!PlatformUtils.isWeb) {
      await Workmanager().initialize(callbackDispatcher);
    }
  }

  static Future<void> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }

    final IOSFlutterLocalNotificationsPlugin? iosImplementation =
        _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();

    if (iosImplementation != null) {
      await iosImplementation.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  static Future<void> showDailyReminderNotification() async {
    try {
      final apiService = ApiService();
      final restaurants = await apiService.getRestaurants();

      if (restaurants.isNotEmpty) {
        final random = Random();
        final randomRestaurant =
            restaurants[random.nextInt(restaurants.length)];

        await _showNotification(
          id: 1,
          title: 'Waktunya Makan Siang! 🍽️',
          body:
              'Bagaimana kalau makan di ${randomRestaurant.name}? Rating ${randomRestaurant.rating} ⭐',
          payload: randomRestaurant.id,
        );
      } else {
        await _showNotification(
          id: 1,
          title: 'Waktunya Makan Siang! 🍽️',
          body: 'Jangan lupa makan siang hari ini!',
        );
      }
    } catch (e) {
      await _showNotification(
        id: 1,
        title: 'Waktunya Makan Siang! 🍽️',
        body: 'Jangan lupa makan siang hari ini!',
      );
    }
  }

  static Future<void> scheduleDailyReminder() async {
    if (PlatformUtils.isWeb) {
      debugPrint('scheduleDailyReminder: skipped on web');
      return;
    }

    await cancelDailyReminder();

    await _scheduleWithWorkManager();
    await _scheduleWithLocalNotifications();
  }

  static Future<void> _scheduleWithWorkManager() async {
    if (PlatformUtils.isWeb) return;

    await Workmanager().registerPeriodicTask(
      _workManagerTask,
      _workManagerTask,
      frequency: const Duration(hours: 24),
      initialDelay: _getDurationUntil11AM(),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  static Future<void> _scheduleWithLocalNotifications() async {
    if (PlatformUtils.isWeb) return;

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      1,
      'Waktunya Makan Siang! 🍽️',
      'Cek rekomendasi restoran favorit hari ini!',
      _nextInstanceOf11AM(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(''),
          actions: <AndroidNotificationAction>[
            AndroidNotificationAction(
              'explore_action',
              'Jelajahi Restoran',
              showsUserInterface: true,
            ),
          ],
        ),
        iOS: DarwinNotificationDetails(categoryIdentifier: 'reminder_category'),
      ),
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Duration _getDurationUntil11AM() {
    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, 11, 0);

    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    return scheduledTime.difference(now);
  }

  static tz.TZDateTime _nextInstanceOf11AM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      11,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  static Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(''),
          ticker: 'Restaurant Reminder',
          actions: <AndroidNotificationAction>[
            AndroidNotificationAction(
              'explore_action',
              'Jelajahi Restoran',
              showsUserInterface: true,
            ),
            AndroidNotificationAction('dismiss_action', 'Nanti'),
          ],
        );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          categoryIdentifier: 'reminder_category',
          sound: 'default.wav',
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  static Future<void> cancelDailyReminder() async {
    if (PlatformUtils.isWeb) {
      debugPrint('cancelDailyReminder: skipped on web');
      return;
    }

    await _flutterLocalNotificationsPlugin.cancel(1);
    await Workmanager().cancelByUniqueName(_workManagerTask);
  }

  static Future<void> cancelAllNotifications() async {
    if (PlatformUtils.isWeb) {
      debugPrint('cancelAllNotifications: skipped on web');
      return;
    }

    await _flutterLocalNotificationsPlugin.cancelAll();
    await Workmanager().cancelAll();
  }

  static Future<void> showInstantTestNotification() async {
    if (PlatformUtils.isWeb) {
      debugPrint('showInstantTestNotification: skipped on web');
      return;
    }

    await _showNotification(
      id: 999,
      title: 'Test Notifikasi 🔔',
      body: 'Notifikasi pengingat harian berhasil diatur!',
    );
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      switch (task) {
        case 'daily_reminder_task':
          await NotificationHelper.showDailyReminderNotification();
          break;
        default:
          debugPrint('Unknown task: $task');
      }
      return Future.value(true);
    } catch (e) {
      debugPrint('WorkManager task failed: $e');
      return Future.value(false);
    }
  });
}
