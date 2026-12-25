/// Các hàm thuần xử lý chu kỳ tháng theo quy tắc nghiệp vụ trong spec mục 5.
library;

const int _maxMonthStartDay = 28;

/// Khóa tháng dạng "YYYY-MM" của chu kỳ chứa [date].
///
/// Chu kỳ bắt đầu vào [monthStartDay] (1–28, thường là ngày nhận lương).
/// Ngày trước [monthStartDay] thuộc về chu kỳ đã bắt đầu từ tháng trước.
String monthKeyFor(DateTime date, int monthStartDay) {
  assert(
    monthStartDay >= 1 && monthStartDay <= _maxMonthStartDay,
    'monthStartDay phải nằm trong khoảng từ 1 đến $_maxMonthStartDay',
  );
  final monthOffset = date.day >= monthStartDay ? 0 : -1;
  return _formatMonthKey(DateTime(date.year, date.month + monthOffset));
}

/// Dịch [monthKey] đi [offset] tháng (âm là lùi về trước).
String shiftMonthKey(String monthKey, int offset) {
  final month = monthOf(monthKey);
  return _formatMonthKey(DateTime(month.year, month.month + offset));
}

/// Ngày đầu tháng dương lịch ứng với [monthKey].
DateTime monthOf(String monthKey) {
  final parts = monthKey.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]));
}

/// Ngày đầu tiên của chu kỳ [monthKey].
DateTime cycleStart(String monthKey, int monthStartDay) {
  final month = monthOf(monthKey);
  return DateTime(month.year, month.month, monthStartDay);
}

/// Số ngày còn lại của chu kỳ [monthKey], tính cả [today].
/// Chu kỳ đã qua trả về 0, chu kỳ chưa tới trả về đủ số ngày của chu kỳ.
int remainingDaysInCycle(String monthKey, int monthStartDay, DateTime today) {
  final start = cycleStart(monthKey, monthStartDay);
  final end = cycleStart(shiftMonthKey(monthKey, 1), monthStartDay);
  final from = today.isBefore(start) ? start : today;
  final remaining = daysBetween(from, end);
  return remaining < 0 ? 0 : remaining;
}

/// Số ngày lịch từ [from] đến [to]; dùng UTC để không lệch khi đổi giờ mùa.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Ngày [day] của tháng, lùi về cuối tháng nếu tháng đó ngắn hơn.
DateTime clampedDate(int year, int month, int day) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, day > lastDay ? lastDay : day);
}

/// Khóa ngày dạng "YYYY-MM-DD" dùng cho `loggedDays`.
String dayKeyFor(DateTime date) =>
    '${_formatMonthKey(date)}-${_twoDigits(date.day)}';

String _formatMonthKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${_twoDigits(date.month)}';

String _twoDigits(int value) => value.toString().padLeft(2, '0');
