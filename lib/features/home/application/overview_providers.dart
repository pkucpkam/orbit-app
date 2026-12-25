import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/streak.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/features/budgets/domain/budget_math.dart';
import 'package:quy_dao/features/home/domain/month_overview.dart';
import 'package:quy_dao/features/home/domain/streak_calculator.dart';
import 'package:quy_dao/features/recurring/application/fixed_expense_providers.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';

final monthOverviewProvider = Provider<MonthOverview>((ref) {
  final budgets = ref.watch(selectedMonthBudgetsProvider);
  final today = ref.watch(todayProvider);
  return MonthOverview(
    summary: ref.watch(selectedMonthSummaryProvider),
    plannedIncome: plannedTotal(budgets, TransactionType.income),
    plannedExpense: plannedTotal(budgets, TransactionType.expense),
    monthlySavingNeeded: ref
        .watch(activeGoalsProvider)
        .fold(0, (total, goal) => total + monthlyNeededFor(goal, today)),
    remainingDays: remainingDaysInCycle(
      ref.watch(selectedMonthKeyProvider),
      ref.watch(monthStartDayProvider),
      today,
    ),
    unpaidFixedExpense: unpaidTotal(ref.watch(fixedExpenseItemsProvider)),
  );
}, name: 'monthOverviewProvider');

final streakProvider = Provider<Streak>((ref) {
  final summaries = ref.watch(monthSummariesStreamProvider).value;
  final loggedDays = <String>[
    ...?summaries?.values.expand((summary) => summary.loggedDays),
  ];
  return calculateStreak(loggedDays, ref.watch(todayProvider));
}, name: 'streakProvider');
