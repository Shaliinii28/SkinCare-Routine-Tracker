import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:hive/hive.dart';
import '../constants/app_constants.dart';
import 'package:skinglow/core/utils/app_logger.dart';

/// Notification service for routine reminders
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Cute notification messages
  final List<String> _morningMessages = [
    "Good morning! ☀️ Time for your morning glow routine!",
    "Rise and shine! ✨ Your skin is ready for some love!",
    "Morning, beautiful! 🌸 Let's start the day with radiant skin!",
    "Wake up and glow! 💫 Your morning routine awaits!",
    "Good morning! 🌞 Time to pamper your lovely skin!",
  ];

  final List<String> _nightMessages = [
    "Sweet dreams! 🌙 Don't forget your night routine!",
    "Bedtime skincare! ✨ Your skin deserves this care!",
    "Night-night! 💤 Time for your evening glow routine!",
    "Beauty sleep starts here! 🌟 Quick night routine?",
    "Good evening! 🌛 Let's end the day with self-care!",
  ];

  final List<String> _missedMessages = [
    "Hey! 💕 We missed you today. Quick routine check-in?",
    "Don't break your streak! 🔥 Log your routine when you can!",
    "Your skin journey is important! 🌸 Check in with us?",
    "Missing you! 💫 A quick routine update would be lovely!",
    "Keep going! ⭐ Your consistency is amazing!",
  ];

  /// Initialize notifications
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();

    // Android settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
  }

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    // Handle notification tap - navigate to appropriate screen
    // This will be handled by the app's routing system
  }

  /// Request permission (especially for iOS and Android 13+)
  Future<bool> requestPermission() async {
    if (!_initialized) await initialize();

    try {
      // For Android
      final androidImplementation = 
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      
      // For iOS
      final iosImplementation = 
          _notifications.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();

      bool? androidGranted;
      bool? iosGranted;

      if (androidImplementation != null) {
        // Request notification permission for Android 13+
        androidGranted = await androidImplementation.requestNotificationsPermission();
        AppLogger.log('Android notification permission: $androidGranted');
        
        // Request exact alarm permission for Android 12+
        final alarmGranted = await androidImplementation.requestExactAlarmsPermission();
        AppLogger.log('Android exact alarm permission: $alarmGranted');
      }

      if (iosImplementation != null) {
        iosGranted = await iosImplementation.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        AppLogger.log('iOS notification permission: $iosGranted');
      }

      final granted = androidGranted ?? iosGranted ?? true; // Default true for older Android
      AppLogger.log('Final permission result: $granted');
      return granted;
    } catch (e) {
      AppLogger.log('Error requesting notification permission: $e');
      return false;
    }
  }

  /// Schedule morning routine reminder
  Future<void> scheduleMorningReminder(int hour, int minute) async {
    if (!_initialized) await initialize();

    await _notifications.zonedSchedule(
      0, // ID for morning reminder
      'Morning Routine ☀️',
      _morningMessages[DateTime.now().day % _morningMessages.length],
      _nextInstanceOfTime(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'morning_routine',
          'Morning Routine',
          channelDescription: 'Daily morning skincare routine reminder',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          sound: const RawResourceAndroidNotificationSound('notification'),
        ),
        iOS: const DarwinNotificationDetails(
          sound: 'default',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule night routine reminder
  Future<void> scheduleNightReminder(int hour, int minute) async {
    if (!_initialized) await initialize();

    await _notifications.zonedSchedule(
      1, // ID for night reminder
      'Night Routine 🌙',
      _nightMessages[DateTime.now().day % _nightMessages.length],
      _nextInstanceOfTime(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'night_routine',
          'Night Routine',
          channelDescription: 'Daily night skincare routine reminder',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          sound: const RawResourceAndroidNotificationSound('notification'),
        ),
        iOS: const DarwinNotificationDetails(
          sound: 'default',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule missed routine reminder (once a day at noon)
  Future<void> scheduleMissedRoutineCheck() async {
    if (!_initialized) await initialize();

    await _notifications.zonedSchedule(
      2, // ID for missed reminder
      'Quick Check-in 💫',
      _missedMessages[DateTime.now().day % _missedMessages.length],
      _nextInstanceOfTime(12, 0), // Noon
      NotificationDetails(
        android: AndroidNotificationDetails(
          'missed_routine',
          'Missed Routine',
          channelDescription: 'Gentle reminder for missed routines',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          sound: 'default',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Send immediate motivational notification
  Future<void> sendMotivationalNotification(String message) async {
    if (!_initialized) await initialize();

    await _notifications.show(
      999, // ID for one-time notifications
      'You\'re doing great! 🌟',
      message,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'motivation',
          'Motivation',
          channelDescription: 'Motivational messages',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          sound: 'default',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  /// Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Setup all routine reminders based on user preferences
  Future<void> setupRoutineReminders() async {
    if (!_initialized) await initialize();

    try {
      // Get user preferences from Hive
      final box = Hive.box(AppConstants.settingsBox);
      final notificationsEnabled = box.get('notificationsEnabled', defaultValue: false) as bool;

      AppLogger.log('Setting up reminders - enabled: $notificationsEnabled');

      if (!notificationsEnabled) {
        AppLogger.log('Notifications disabled, cancelling all');
        await cancelAllNotifications();
        return;
      }

      // Get reminder times
      final morningTime = box.get('morningReminderTime', defaultValue: '07:00') as String;
      final nightTime = box.get('nightReminderTime', defaultValue: '21:00') as String;

      AppLogger.log('Morning time: $morningTime, Night time: $nightTime');

      // Parse times
      final morningParts = morningTime.split(':');
      final nightParts = nightTime.split(':');

      // Schedule reminders
      await scheduleMorningReminder(
        int.parse(morningParts[0]),
        int.parse(morningParts[1]),
      );
      AppLogger.log('Morning reminder scheduled for $morningTime');

      await scheduleNightReminder(
        int.parse(nightParts[0]),
        int.parse(nightParts[1]),
      );
      AppLogger.log('Night reminder scheduled for $nightTime');

      // Optional: Schedule missed routine check
      await scheduleMissedRoutineCheck();
      AppLogger.log('Missed routine check scheduled');
      
      AppLogger.log('All reminders scheduled successfully');
    } catch (e) {
      AppLogger.log('Error setting up reminders: $e');
    }
  }

  /// Helper to get next instance of a specific time
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If time has passed for today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}