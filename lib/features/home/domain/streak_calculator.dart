import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/streak.dart';

/// Tính chuỗi ngày ghi chép từ các khóa ngày "YYYY-MM-DD" (MOT-1).
///
/// Hôm nay chưa ghi chép thì chuỗi tính đến hôm qua vẫn được giữ, vì người
/// dùng còn thời gian đến hết ngày.
Streak calculateStreak(Iterable<String> loggedDays, DateTime today) {
  final days = loggedDays.toSet().toList()..sort();
  if (days.isEmpty) return const Streak();

  var longest = 0;
  var running = 0;
  DateTime? previous;
  for (final key in days) {
    final day = DateTime.parse(key);
    final isNextDay = previous != null && daysBetween(previous, day) == 1;
    running = isNextDay ? running + 1 : 1;
    if (running > longest) longest = running;
    previous = day;
  }

  return Streak(
    currentStreak: _streakEndingAt(days.toSet(), today),
    longestStreak: longest,
    lastLogDate: days.last,
  );
}

int _streakEndingAt(Set<String> days, DateTime today) {
  var offset = days.contains(dayKeyFor(today)) ? 0 : 1;
  var length = 0;
  while (days.contains(
    dayKeyFor(DateTime(today.year, today.month, today.day - offset)),
  )) {
    length++;
    offset++;
  }
  return length;
}
