import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/month_summary.dart';
import 'package:quy_dao/data/models/transaction.dart';

enum ReportPeriod { month, quarter, year }

/// Tổng chi của một danh mục trong kỳ báo cáo.
typedef CategoryTotal = ({String categoryId, int amount});

/// Các khóa tháng thuộc kỳ [period] chứa tháng [anchorMonthKey].
List<String> monthKeysForPeriod(ReportPeriod period, String anchorMonthKey) {
  final month = monthOf(anchorMonthKey).month;
  final (monthsBefore, length) = switch (period) {
    ReportPeriod.month => (0, 1),
    ReportPeriod.quarter => ((month - 1) % 3, 3),
    ReportPeriod.year => (month - 1, 12),
  };
  final first = shiftMonthKey(anchorMonthKey, -monthsBefore);
  return List<String>.generate(length, (i) => shiftMonthKey(first, i));
}

/// Các tháng của biểu đồ xu hướng: 12 tháng cho kỳ năm, còn lại là 6 tháng
/// kết thúc tại tháng cuối của kỳ.
List<String> trendMonthKeys(ReportPeriod period, String anchorMonthKey) {
  final lastMonth = monthKeysForPeriod(period, anchorMonthKey).last;
  final length = period == ReportPeriod.year ? 12 : 6;
  return List<String>.generate(
    length,
    (i) => shiftMonthKey(lastMonth, i - length + 1),
  );
}

/// Id của phần chi không gắn với danh mục nào.
const String uncategorizedId = '';

/// Chi tiêu theo danh mục, lớn nhất trước; tổng luôn bằng tổng chi của kỳ.
///
/// `byCategory` gộp cả thu lẫn chi, nên danh mục không rõ loại (dữ liệu cũ
/// thiếu danh mục) không thể coi là chi. Phần chi chưa phân loại được tính bằng
/// tổng chi trừ các danh mục chi đã biết.
List<CategoryTotal> expenseByCategory(
  Iterable<MonthSummary> summaries,
  Map<String, Category> categories,
) {
  final totals = <String, int>{};
  var uncategorized = 0;
  for (final summary in summaries) {
    uncategorized += summary.totalExpense;
    summary.byCategory.forEach((id, amount) {
      if (categories[id]?.type != TransactionType.expense) return;
      totals[id] = (totals[id] ?? 0) + amount;
      uncategorized -= amount;
    });
  }
  totals[uncategorizedId] = uncategorized;
  return <CategoryTotal>[
    for (final MapEntry(key: id, value: amount) in totals.entries)
      if (amount > 0) (categoryId: id, amount: amount),
  ]..sort((a, b) => b.amount.compareTo(a.amount));
}

/// Số khoản chi lớn nhất hiện trong báo cáo.
const int topExpenseCount = 5;

/// Những khoản chi lớn nhất trong [transactions].
List<Transaction> topExpenses(
  Iterable<Transaction> transactions, {
  int limit = topExpenseCount,
}) {
  final expenses =
      transactions.where((tx) => tx.type == TransactionType.expense).toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));
  return expenses.take(limit).toList();
}
