import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/data/models/budget.dart';

const int budgetWarningPercent = 80;
const int budgetFullPercent = 100;

/// Tổng dự tính của một loại ('income' hoặc 'expense').
int plannedTotal(Iterable<Budget> budgets, String type) => budgets
    .where((budget) => budget.type == type)
    .fold(0, (total, budget) => total + budget.plannedAmount);

/// Mức cảnh báo cao nhất vừa bị vượt khi chi tiêu tăng từ [spentBefore] lên
/// [spentAfter]; `null` nếu không vượt thêm mức nào (BUD-4).
int? crossedBudgetLevel({
  required int planned,
  required int spentBefore,
  required int spentAfter,
}) {
  final before = percentOf(spentBefore, planned);
  final after = percentOf(spentAfter, planned);
  for (final level in const <int>[budgetFullPercent, budgetWarningPercent]) {
    if (before < level && after >= level) return level;
  }
  return null;
}
