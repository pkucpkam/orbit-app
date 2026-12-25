import 'dart:developer' as developer;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Một thông báo hẹn giờ theo giờ Việt Nam.
typedef LocalReminder = ({DateTime time, String title, String body});

/// Nhóm lời nhắc. Mỗi nhóm giữ một dải id riêng để đặt lại lịch của nhóm này
/// không đụng nhóm kia. Tổng số phải dưới 64, giới hạn của iOS.
enum ReminderKind {
  daily(baseId: 2100, maxCount: 14),
  fixedExpense(baseId: 2200, maxCount: 30);

  const ReminderKind({required this.baseId, required this.maxCount});

  final int baseId;
  final int maxCount;
}

/// Dịch vụ thông báo cục bộ: nhắc ghi chép (NOT-1), nhắc hạn khoản cố
/// định (TXN-6) và cảnh báo ngân sách (BUD-4). Lỗi được ghi log chứ không ném ra vì thông báo chỉ là phần phụ.
abstract interface class NotificationService {
  Future<void> initialize();

  /// Xin quyền hiển thị thông báo. Android 13+ và iOS mặc định là tắt.
  Future<bool> requestPermission();

  /// Thay toàn bộ lịch của [kind] bằng [reminders]; danh sách rỗng là tắt.
  Future<void> replaceReminders(
    ReminderKind kind,
    List<LocalReminder> reminders,
  );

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

  static const NotificationDetails _fixedExpenseDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'orbit_fixed_expense_channel',
      AppStrings.fixedChannelName,
      channelDescription: AppStrings.fixedChannelDescription,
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

  /// Các lần đặt lịch chạy nối tiếp, nếu không lượt cũ chạy chậm có thể ghi đè
  /// lịch mới hơn.
  Future<void> _scheduling = Future<void>.value();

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
  Future<void> replaceReminders(
    ReminderKind kind,
    List<LocalReminder> reminders,
  ) => _scheduling = _scheduling.then(
    (_) => _guard(() => _replaceReminders(kind, reminders)),
  );

  Future<void> _replaceReminders(
    ReminderKind kind,
    List<LocalReminder> reminders,
  ) async {
    await initialize();
    for (var index = 0; index < kind.maxCount; index++) {
      await _plugin.cancel(id: kind.baseId + index);
    }
    final now = tz.TZDateTime.now(tz.local);
    for (final (index, reminder) in reminders.take(kind.maxCount).indexed) {
      final time = _toLocalZone(reminder.time);
      if (!time.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: kind.baseId + index,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: time,
        notificationDetails: switch (kind) {
          ReminderKind.daily => _dailyDetails,
          ReminderKind.fixedExpense => _fixedExpenseDetails,
        },
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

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

  static tz.TZDateTime _toLocalZone(DateTime time) => tz.TZDateTime(
    tz.local,
    time.year,
    time.month,
    time.day,
    time.hour,
    time.minute,
  );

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
