import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/home/domain/month_overview.dart';

/// Tình trạng của tháng hiện tại, quyết định câu động lực trên Tổng quan.
enum MonthMood { justStarted, noPlan, comfortable, nearLimit, overLimit }

const int _nearLimitPercent = 80;

MonthMood monthMood(MonthOverview overview) {
  final summary = overview.summary;
  if (summary.totalIncome == 0 && summary.totalExpense == 0) {
    return MonthMood.justStarted;
  }
  if (!overview.hasPlan) return MonthMood.noPlan;
  if (overview.remainingToSpend < 0) return MonthMood.overLimit;
  return overview.usedPercent >= _nearLimitPercent || overview.freeToSpend == 0
      ? MonthMood.nearLimit
      : MonthMood.comfortable;
}

/// Số phần trăm một mục tiêu tiến thêm trong tháng.
typedef GoalGain = ({String goalName, int percent});

/// Các mục tiêu tiến thêm trong tháng, nhiều nhất trước.
List<GoalGain> goalGains(
  Iterable<Transaction> transactions,
  Iterable<SavingGoal> goals,
) {
  final savedByGoal = <String, int>{};
  for (final tx in transactions) {
    final goalId = tx.goalId;
    if (tx.type != TransactionType.saving || goalId == null) continue;
    final amount = tx.isWithdrawal ? -tx.amount : tx.amount;
    savedByGoal[goalId] = (savedByGoal[goalId] ?? 0) + amount;
  }
  return <GoalGain>[
    for (final goal in goals)
      if (percentOf(savedByGoal[goal.id] ?? 0, goal.targetAmount)
          case final percent when percent > 0)
        (goalName: goal.name, percent: percent),
  ]..sort((a, b) => b.percent.compareTo(a.percent));
}
