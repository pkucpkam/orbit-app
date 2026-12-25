import 'dart:developer' as developer;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Dịch vụ thông báo cục bộ: nhắc ghi chép (NOT-1) và cảnh báo ngân sách
/// (BUD-4). Lỗi được ghi log chứ không ném ra vì thông báo chỉ là phần phụ.
abstract interface class NotificationService {
  Future<void> initialize();

  /// Xin quyền hiển thị thông báo. Android 13+ và iOS mặc định là tắt.
  Future<bool> requestPermission();

  /// Lên lịch nhắc hằng ngày, thay thế lịch cũ nếu có.
  Future<void> scheduleDailyReminder({required int hour, required int minute});

  Future<void> cancelDailyReminder();

  Future<void> showBudgetAlert({
    required String categoryName,
    required int percent,
  });
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _timeZone = 'Asia/Ho_Chi_Minh';
  static const String _androidIcon = '@mipmap/ic_launcher';
  static const int _dailyReminderId = 2100;

  static const NotificationDetails _dailyDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'orbit_daily_channel',
      AppStrings.dailyChannelName,
      channelDescription: AppStrings.dailyChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const NotificationDetails _budgetDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'orbit_budget_channel',
      AppStrings.budgetChannelName,
      channelDescription: AppStrings.budgetChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialization;

  @override
  Future<void> initialize() =>
      _guard(() => _initialization ??= _initializePlugin());

  Future<void> _initializePlugin() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(_timeZone));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_androidIcon),
        // Quyền được xin riêng sau khi người dùng đã vào app.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    var isGranted = false;
    await _guard(() async {
      await initialize();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      isGranted =
          await android?.requestNotificationsPermission() ??
          await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    });
    return isGranted;
  }

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) => _guard(() async {
    await initialize();
    await _plugin.zonedSchedule(
      id: _dailyReminderId,
      title: AppStrings.dailyReminderTitle,
      body: AppStrings.dailyReminderBody,
      scheduledDate: _nextTimeAt(hour, minute),
      notificationDetails: _dailyDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  });

  @override
  Future<void> cancelDailyReminder() =>
      _guard(() => _plugin.cancel(id: _dailyReminderId));

  @override
  Future<void> showBudgetAlert({
    required String categoryName,
    required int percent,
  }) => _guard(() async {
    await initialize();
    await _plugin.show(
      id: Object.hash(categoryName, percent) & 0x7fffffff,
      title: AppStrings.budgetAlertTitle,
      body: AppStrings.budgetUsageNotice(
        percent: percent,
        category: categoryName,
      ),
      notificationDetails: _budgetDetails,
    );
  });

  static tz.TZDateTime _nextTimeAt(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    final today = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    return today.isAfter(now) ? today : today.add(const Duration(days: 1));
  }

  static Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stackTrace) {
      developer.log(
        'Thông báo cục bộ không khả dụng',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => LocalNotificationService(),
  name: 'notificationServiceProvider',
);
