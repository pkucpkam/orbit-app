import 'dart:math' as math;

import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/data/models/month_summary.dart';

/// Số liệu tổng hợp của một tháng cho màn Tổng quan (spec mục 5).
class MonthOverview {
  const MonthOverview({
    required this.summary,
    required this.walletBalance,
    required this.remainingDays,
    this.unpaidFixedExpense = 0,
  });

  final MonthSummary summary;

  /// Tổng số dư hiện tại của các ví đang dùng.
  final int walletBalance;
  final int remainingDays;

  /// Tổng các khoản cố định của tháng chưa được tick là đã chi.
  final int unpaidFixedExpense;

  /// Số tiền thật sự tiêu tự do được. Tick một khoản cố định không làm đổi số
  /// này vì tiền chỉ chuyển từ "để dành" sang "đã chi".
  int get freeToSpend => math.max(0, walletBalance - unpaidFixedExpense);

  /// Tiền trong ví còn thiếu bao nhiêu để trả đủ khoản cố định.
  int get fixedShortfall => unpaidFixedExpense == 0
      ? 0
      : math.max(0, unpaidFixedExpense - walletBalance);

  int get dailyAllowance =>
      remainingDays <= 0 ? 0 : freeToSpend ~/ remainingDays;

  /// Đã chi bao nhiêu phần trăm số thu của tháng.
  int get spentPercent => percentOf(summary.totalExpense, summary.totalIncome);

  int get balance => summary.totalIncome - summary.totalExpense;
}
