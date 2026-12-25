import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/budget.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/month_summary.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/budget_repository.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/budgets/domain/budget_math.dart';
import 'package:quy_dao/features/reports/domain/report_builder.dart';

/// Kỳ báo cáo đang xem: loại kỳ và một tháng nằm trong kỳ đó.
typedef ReportRange = ({ReportPeriod period, String anchorMonthKey});

class ReportRangeNotifier extends Notifier<ReportRange> {
  @override
  ReportRange build() => (
    period: ReportPeriod.month,
    anchorMonthKey: ref.watch(currentMonthKeyProvider),
  );

  void setPeriod(ReportPeriod period) =>
      state = (period: period, anchorMonthKey: state.anchorMonthKey);

  /// Lùi hoặc tiến [offset] kỳ.
  void shift(int offset) {
    final length = monthKeysForPeriod(
      state.period,
      state.anchorMonthKey,
    ).length;
    state = (
      period: state.period,
      anchorMonthKey: shiftMonthKey(state.anchorMonthKey, offset * length),
    );
  }

  void reset() => state = (
    period: state.period,
    anchorMonthKey: ref.read(currentMonthKeyProvider),
  );
}

final reportRangeProvider =
    NotifierProvider.autoDispose<ReportRangeNotifier, ReportRange>(
      ReportRangeNotifier.new,
      name: 'reportRangeProvider',
    );

/// Số liệu đã tính sẵn cho màn Báo cáo.
class ReportData {
  const ReportData({
    required this.monthKeys,
    required this.totalIncome,
    required this.totalExpense,
    required this.plannedIncome,
    required this.plannedExpense,
    required this.categoryTotals,
    required this.trend,
    required this.topExpenses,
  });

  final List<String> monthKeys;
  final int totalIncome;
  final int totalExpense;
  final int plannedIncome;
  final int plannedExpense;
  final List<CategoryTotal> categoryTotals;
  final List<MonthSummary> trend;
  final List<Transaction> topExpenses;

  bool get isEmpty => totalIncome == 0 && totalExpense == 0;
}

final reportDataProvider = Provider.autoDispose<AsyncValue<ReportData>>((ref) {
  final (:period, :anchorMonthKey) = ref.watch(reportRangeProvider);
  final monthKeys = monthKeysForPeriod(period, anchorMonthKey);
  final categories = ref.watch(categoryMapProvider);

  final summaries = ref.watch(monthSummariesStreamProvider);
  final transactions = <AsyncValue<List<Transaction>>>[
    for (final key in monthKeys) ref.watch(transactionsStreamProvider(key)),
  ];
  final budgets = <AsyncValue<List<Budget>>>[
    for (final key in monthKeys) ref.watch(budgetsStreamProvider(key)),
  ];
  for (final source in <AsyncValue<Object?>>[
    summaries,
    ...transactions,
    ...budgets,
  ]) {
    if (source.hasValue) continue;
    return source.hasError
        ? AsyncError<ReportData>(source.error!, source.stackTrace!)
        : const AsyncLoading<ReportData>();
  }

  final byMonth = summaries.requireValue;
  MonthSummary summaryOf(String key) =>
      byMonth[key] ?? MonthSummary(monthKey: key);
  final inPeriod = monthKeys.map(summaryOf).toList();
  final plans = budgets.expand((months) => months.requireValue).toList();

  return AsyncData<ReportData>(
    ReportData(
      monthKeys: monthKeys,
      totalIncome: inPeriod.fold(0, (total, item) => total + item.totalIncome),
      totalExpense: inPeriod.fold(
        0,
        (total, item) => total + item.totalExpense,
      ),
      plannedIncome: plannedTotal(plans, TransactionType.income),
      plannedExpense: plannedTotal(plans, TransactionType.expense),
      categoryTotals: expenseByCategory(inPeriod, categories),
      trend: trendMonthKeys(period, anchorMonthKey).map(summaryOf).toList(),
      topExpenses: topExpenses(
        transactions.expand((months) => months.requireValue),
      ),
    ),
  );
}, name: 'reportDataProvider');
