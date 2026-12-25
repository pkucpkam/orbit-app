/// State dùng chung giữa các tính năng, suy ra từ stream của repository.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/budget.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/month_summary.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/repositories/budget_repository.dart';
import 'package:quy_dao/data/repositories/category_repository.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';
import 'package:quy_dao/data/repositories/wallet_repository.dart';

// ---------------------------------------------------------------------------
// Thời gian
// ---------------------------------------------------------------------------

/// Ngày hôm nay. Được làm mới khi app quay lại từ nền để không giữ ngày cũ
/// nếu người dùng để app mở qua nửa đêm.
class TodayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => _today();

  void refresh() => state = _today();

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}

final todayProvider = NotifierProvider<TodayNotifier, DateTime>(
  TodayNotifier.new,
  name: 'todayProvider',
);

final monthStartDayProvider = Provider<int>(
  (ref) => ref.watch(userProfileStreamProvider).value?.monthStartDay ?? 1,
  name: 'monthStartDayProvider',
);

/// Khóa tháng chứa ngày hôm nay.
final currentMonthKeyProvider = Provider<String>(
  (ref) =>
      monthKeyFor(ref.watch(todayProvider), ref.watch(monthStartDayProvider)),
  name: 'currentMonthKeyProvider',
);

/// Tháng đang xem, dùng chung cho Tổng quan, Giao dịch và Ngân sách.
class SelectedMonthNotifier extends Notifier<String> {
  @override
  String build() => ref.watch(currentMonthKeyProvider);

  void shift(int offset) => state = shiftMonthKey(state, offset);

  void select(String monthKey) => state = monthKey;
}

final selectedMonthKeyProvider =
    NotifierProvider<SelectedMonthNotifier, String>(
      SelectedMonthNotifier.new,
      name: 'selectedMonthKeyProvider',
    );

// ---------------------------------------------------------------------------
// Ví, danh mục, mục tiêu
// ---------------------------------------------------------------------------

/// Ví đang dùng (không gồm ví đã ẩn).
final walletsProvider = Provider<List<Wallet>>((ref) {
  final wallets = ref.watch(allWalletsStreamProvider).value ?? const <Wallet>[];
  return wallets.where((wallet) => !wallet.archived).toList();
}, name: 'walletsProvider');

/// Tra cứu mọi ví theo id, gồm cả ví đã ẩn để hiển thị giao dịch cũ.
final walletMapProvider = Provider<Map<String, Wallet>>((ref) {
  final wallets = ref.watch(allWalletsStreamProvider).value ?? const <Wallet>[];
  return <String, Wallet>{for (final wallet in wallets) wallet.id: wallet};
}, name: 'walletMapProvider');

final categoriesProvider = Provider<List<Category>>((ref) {
  final categories =
      ref.watch(allCategoriesStreamProvider).value ?? const <Category>[];
  return categories.where((category) => !category.archived).toList();
}, name: 'categoriesProvider');

final categoryMapProvider = Provider<Map<String, Category>>((ref) {
  final categories =
      ref.watch(allCategoriesStreamProvider).value ?? const <Category>[];
  return <String, Category>{
    for (final category in categories) category.id: category,
  };
}, name: 'categoryMapProvider');

/// Mục tiêu đang theo đuổi.
final activeGoalsProvider = Provider<List<SavingGoal>>((ref) {
  final goals = ref.watch(allGoalsStreamProvider).value ?? const <SavingGoal>[];
  return goals.where((goal) => goal.status == GoalStatus.active).toList();
}, name: 'activeGoalsProvider');

// ---------------------------------------------------------------------------
// Số liệu của tháng đang xem
// ---------------------------------------------------------------------------

final selectedMonthSummaryProvider = Provider<MonthSummary>((ref) {
  final monthKey = ref.watch(selectedMonthKeyProvider);
  final summaries = ref.watch(monthSummariesStreamProvider).value;
  return summaries?[monthKey] ?? MonthSummary(monthKey: monthKey);
}, name: 'selectedMonthSummaryProvider');

final selectedMonthTransactionsProvider = Provider<List<Transaction>>((ref) {
  final monthKey = ref.watch(selectedMonthKeyProvider);
  return ref.watch(transactionsStreamProvider(monthKey)).value ??
      const <Transaction>[];
}, name: 'selectedMonthTransactionsProvider');

final selectedMonthBudgetsProvider = Provider<List<Budget>>((ref) {
  final monthKey = ref.watch(selectedMonthKeyProvider);
  return ref.watch(budgetsStreamProvider(monthKey)).value ?? const <Budget>[];
}, name: 'selectedMonthBudgetsProvider');
