import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/data/models/month_summary.dart';

/// Số liệu tổng hợp của một tháng cho màn Tổng quan (spec mục 5).
class MonthOverview {
  const MonthOverview({
    required this.summary,
    required this.plannedIncome,
    required this.plannedExpense,
    required this.monthlySavingNeeded,
    required this.remainingDays,
  });

  final MonthSummary summary;
  final int plannedIncome;
  final int plannedExpense;

  /// Tổng số tiền cần gom trong tháng cho mọi mục tiêu đang theo đuổi.
  final int monthlySavingNeeded;
  final int remainingDays;

  /// Có đủ dữ liệu dự tính để trả lời "còn có thể chi bao nhiêu".
  bool get hasPlan => plannedExpense > 0 || plannedIncome > 0;

  /// Hạn mức chi của tháng. Chưa đặt dự tính chi thì suy ra từ dự tính thu
  /// sau khi để dành phần cần gom cho mục tiêu.
  int get spendingLimit =>
      plannedExpense > 0 ? plannedExpense : plannedIncome - monthlySavingNeeded;

  int get remainingToSpend => spendingLimit - summary.totalExpense;

  /// Đã vượt hạn mức hoặc tháng đã qua thì không còn mức chi mỗi ngày.
  int get dailyAllowance => remainingDays <= 0 || remainingToSpend <= 0
      ? 0
      : remainingToSpend ~/ remainingDays;

  int get usedPercent => percentOf(summary.totalExpense, spendingLimit);

  int get actualBalance => summary.totalIncome - summary.totalExpense;

  int get plannedBalance => plannedIncome - plannedExpense;

  int get balanceDifference => actualBalance - plannedBalance;
}
