import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';

/// Một lần nhắc gộp mọi khoản cùng hạn để không gửi nhiều thông báo một lúc.
typedef FixedExpenseReminder = ({
  DateTime time,
  bool isDueToday,
  List<FixedExpenseItem> items,
});

const int _reminderHour = 9;

/// Lịch nhắc các khoản chưa chi: 9 giờ sáng hôm trước ngày đến hạn, nếu đã lỡ
/// thì 9 giờ sáng ngày đến hạn. Khoản đã quá hạn không nhắc nữa để tránh gây áp
/// lực; danh sách trên Tổng quan vẫn làm nổi khoản đó.
List<FixedExpenseReminder> fixedExpenseReminders(
  Iterable<FixedExpenseItem> items,
  DateTime now,
) {
  final itemsByDueDate = <DateTime, List<FixedExpenseItem>>{};
  for (final item in items) {
    if (item.payment != null) continue;
    itemsByDueDate.putIfAbsent(item.dueDate, () => []).add(item);
  }

  final reminders = <FixedExpenseReminder>[];
  itemsByDueDate.forEach((dueDate, items) {
    final dayBefore = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day - 1,
      _reminderHour,
    );
    final onDueDate = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
      _reminderHour,
    );
    if (dayBefore.isAfter(now)) {
      reminders.add((time: dayBefore, isDueToday: false, items: items));
    } else if (onDueDate.isAfter(now)) {
      reminders.add((time: onDueDate, isDueToday: true, items: items));
    }
  });
  return reminders..sort((a, b) => a.time.compareTo(b.time));
}
