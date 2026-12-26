import 'dart:math' as math;

import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';

/// Khoản chi cố định có tổng phải trả là trả góp: vẫn tick hằng tháng nhưng tự
/// dừng khi trả đủ (TXN-7).
bool isInstallment(RecurringTransaction recurring) =>
    recurring.dueDay != null && recurring.installmentTotal != null;

/// Tiến độ của một khoản trả góp, luôn tính từ giao dịch chi thật (ADR-0006).
class InstallmentProgress {
  const InstallmentProgress({
    required this.plan,
    required this.paid,
    required this.nextMonthKey,
    required this.monthStartDay,
  });

  /// [payments] là mọi giao dịch gắn với [plan], của tất cả các tháng.
  factory InstallmentProgress.of(
    RecurringTransaction plan, {
    required Iterable<Transaction> payments,
    required String currentMonthKey,
    required int monthStartDay,
  }) {
    final expenses = payments.where((tx) => tx.type == TransactionType.expense);
    final isCurrentPaid = expenses.any((tx) => tx.monthKey == currentMonthKey);
    return InstallmentProgress(
      plan: plan,
      paid: expenses.fold(
        plan.installmentPaidBefore,
        (total, tx) => total + tx.amount,
      ),
      nextMonthKey: isCurrentPaid
          ? shiftMonthKey(currentMonthKey, 1)
          : currentMonthKey,
      monthStartDay: monthStartDay,
    );
  }

  final RecurringTransaction plan;

  /// Đã trả, gồm cả phần trả trước khi theo dõi trong app.
  final int paid;

  /// Chu kỳ của kỳ trả tiếp theo.
  final String nextMonthKey;
  final int monthStartDay;

  int get total => plan.installmentTotal ?? 0;
  int get remaining => math.max(0, total - paid);
  bool get isPaidOff => remaining == 0;
  int get percent => math.min(100, percentOf(paid, total));
  double get ratio => total <= 0 ? 0 : (paid / total).clamp(0.0, 1.0);

  /// Số kỳ còn lại nếu mỗi tháng trả đúng mức đã đặt; kỳ cuối có thể ít hơn.
  int get remainingPeriods =>
      plan.amount <= 0 ? 0 : (remaining + plan.amount - 1) ~/ plan.amount;

  /// Hạn của kỳ tới, `null` khi đã trả xong.
  DateTime? get nextDueDate => isPaidOff ? null : _dueDateIn(nextMonthKey);

  /// Hạn của kỳ cuối, `null` khi đã trả xong hoặc chưa biết mức trả mỗi kỳ.
  DateTime? get finalDueDate => remainingPeriods == 0
      ? null
      : _dueDateIn(shiftMonthKey(nextMonthKey, remainingPeriods - 1));

  /// Số tiền còn phải trả ở chu kỳ [monthKey]; 0 nếu tới lúc đó đã trả xong.
  /// Kỳ cuối chỉ thu phần còn thiếu.
  int amountDueIn(String monthKey) {
    final next = monthOf(nextMonthKey);
    final month = monthOf(monthKey);
    final periodsBefore = math.max(
      0,
      (month.year - next.year) * 12 + month.month - next.month,
    );
    final left = remaining - periodsBefore * plan.amount;
    return left.clamp(0, plan.amount);
  }

  DateTime _dueDateIn(String monthKey) =>
      dueDateInCycle(monthKey, monthStartDay, plan.dueDay!);
}
