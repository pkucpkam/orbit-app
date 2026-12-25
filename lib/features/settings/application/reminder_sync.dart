import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/notification_service.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';

/// Hôm nay đã ghi khoản nào hoặc bấm "hôm nay không chi" chưa.
/// `null` khi chưa tải xong.
final isTodayLoggedProvider = Provider.autoDispose<bool?>((ref) {
  final today = dayKeyFor(ref.watch(todayProvider));
  return ref
      .watch(monthSummariesStreamProvider)
      .value
      ?.values
      .any((summary) => summary.loggedDays.contains(today));
}, name: 'isTodayLoggedProvider');

/// Hỏi quyền thông báo một lần mỗi phiên, không hỏi lại mỗi khi đặt lịch.
final notificationPermissionProvider = FutureProvider<bool>(
  (ref) => ref.watch(notificationServiceProvider).requestPermission(),
  name: 'notificationPermissionProvider',
);

/// Giữ lịch nhắc trên thiết bị khớp với giờ nhắc trong hồ sơ, kể cả khi giờ
/// được đổi từ một thiết bị khác. Ngày đã ghi chép thì không nhắc nữa.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final reminderTime = ref.watch(
    userProfileStreamProvider.select((profile) => profile.value?.reminderTime),
  );
  final isTodayLogged = ref.watch(isTodayLoggedProvider);
  ref.watch(todayProvider);
  if (reminderTime == null || isTodayLogged == null) return;

  final notifications = ref.watch(notificationServiceProvider);
  if (reminderTime == UserProfile.reminderOff) {
    await notifications.replaceReminders(
      ReminderKind.daily,
      const <LocalReminder>[],
    );
    return;
  }
  final (hour, minute) = parseReminderTime(reminderTime);
  await ref.watch(notificationPermissionProvider.future);
  await notifications.replaceReminders(ReminderKind.daily, [
    for (final time in dailyReminderTimes(
      now: DateTime.now(),
      hour: hour,
      minute: minute,
      isTodayLogged: isTodayLogged,
    ))
      (
        time: time,
        title: AppStrings.dailyReminderTitle,
        body: AppStrings.dailyReminderBody,
      ),
  ]);
}, name: 'reminderSyncProvider');

/// Giờ nhắc của những ngày tới, đủ [ReminderKind.daily] lần.
///
/// Dùng nhiều lịch đơn thay vì một lịch lặp vì lịch lặp không bỏ được riêng
/// ngày hôm nay. Mỗi lần mở app lịch lại được nối dài.
List<DateTime> dailyReminderTimes({
  required DateTime now,
  required int hour,
  required int minute,
  required bool isTodayLogged,
}) {
  final today = DateTime(now.year, now.month, now.day, hour, minute);
  final firstOffset = isTodayLogged || !today.isAfter(now) ? 1 : 0;
  return <DateTime>[
    for (var index = 0; index < ReminderKind.daily.maxCount; index++)
      DateTime(
        now.year,
        now.month,
        now.day + firstOffset + index,
        hour,
        minute,
      ),
  ];
}

/// Đọc "HH:mm"; dữ liệu hỏng thì quay về giờ mặc định.
(int hour, int minute) parseReminderTime(String text) {
  final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text);
  final hour = int.tryParse(match?.group(1) ?? '');
  final minute = int.tryParse(match?.group(2) ?? '');
  if (hour == null || minute == null || hour > 23 || minute > 59) {
    return (21, 0);
  }
  return (hour, minute);
}

String formatReminderTime(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
