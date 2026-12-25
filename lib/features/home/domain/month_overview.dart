import 'dart:math' as math;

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
    this.unpaidFixedExpense = 0,
  });

  final MonthSummary summary;
  final int plannedIncome;
  final int plannedExpense;

  /// Tổng số tiền cần gom trong tháng cho mọi mục tiêu đang theo đuổi.
  final int monthlySavingNeeded;
  final int remainingDays;

  /// Tổng các khoản cố định của tháng chưa được tick là đã chi.
  final int unpaidFixedExpense;

  /// Có đủ dữ liệu dự tính để trả lời "còn có thể chi bao nhiêu".
  bool get hasPlan => plannedExpense > 0 || plannedIncome > 0;

  /// Hạn mức chi của tháng. Chưa đặt dự tính chi thì suy ra từ dự tính thu
  /// sau khi để dành phần cần gom cho mục tiêu.
  int get spendingLimit =>
      plannedExpense > 0 ? plannedExpense : plannedIncome - monthlySavingNeeded;

  /// Phần hạn mức chưa dùng, gồm cả tiền sẽ phải trả cho khoản cố định.
  int get remainingToSpend => spendingLimit - summary.totalExpense;

  /// Tiền cần để dành cho khoản cố định chưa chi. Tháng đã qua thì không còn
  /// gì để giữ lại.
  int get reservedForFixed => remainingDays <= 0 ? 0 : unpaidFixedExpense;

  /// Số tiền thật sự tiêu tự do được. Tick một khoản cố định không làm đổi số
  /// này vì tiền chỉ chuyển từ "để dành" sang "đã chi".
  int get freeToSpend => math.max(0, remainingToSpend - reservedForFixed);

  /// Phần hạn mức còn lại thiếu bao nhiêu để trả đủ khoản cố định.
  int get fixedShortfall => remainingToSpend < 0
      ? 0
      : math.max(0, reservedForFixed - remainingToSpend);

  /// Đã vượt hạn mức hoặc tháng đã qua thì không còn mức chi mỗi ngày.
  int get dailyAllowance =>
      remainingDays <= 0 ? 0 : freeToSpend ~/ remainingDays;

  int get usedPercent => percentOf(summary.totalExpense, spendingLimit);

  int get actualBalance => summary.totalIncome - summary.totalExpense;

  int get plannedBalance => plannedIncome - plannedExpense;

  int get balanceDifference => actualBalance - plannedBalance;
}
