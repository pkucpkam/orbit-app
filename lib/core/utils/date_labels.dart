import 'package:intl/intl.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/utils/month_key.dart';

final DateFormat _fullDate = DateFormat('dd/MM/yyyy');
final DateFormat _shortDate = DateFormat('dd/MM');

String formatDate(DateTime date) => _fullDate.format(date);

String formatShortDate(DateTime date) => _shortDate.format(date);

/// "2026-10" -> "Tháng 10/2026".
String formatMonthLabel(String monthKey) {
  final month = monthOf(monthKey);
  return AppStrings.monthLabel(month.month, month.year);
}

/// "Hôm nay", "Hôm qua" hoặc "Thứ Hai, 12/10/2026".
String formatRelativeDay(DateTime date, DateTime today) =>
    switch (daysBetween(date, today)) {
      0 => AppStrings.today,
      1 => AppStrings.yesterday,
      _ => '${AppStrings.weekdays[date.weekday - 1]}, ${formatDate(date)}',
    };
