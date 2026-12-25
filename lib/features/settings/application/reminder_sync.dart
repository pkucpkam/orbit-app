import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/notification_service.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';

/// Giữ lịch nhắc trên thiết bị khớp với giờ nhắc trong hồ sơ, kể cả khi giờ
/// được đổi từ một thiết bị khác.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final reminderTime = ref.watch(
    userProfileStreamProvider.select((profile) => profile.value?.reminderTime),
  );
  if (reminderTime == null) return;

  final notifications = ref.watch(notificationServiceProvider);
  if (reminderTime == UserProfile.reminderOff) {
    await notifications.cancelDailyReminder();
    return;
  }
  final (hour, minute) = parseReminderTime(reminderTime);
  await notifications.requestPermission();
  await notifications.scheduleDailyReminder(hour: hour, minute: minute);
}, name: 'reminderSyncProvider');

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
