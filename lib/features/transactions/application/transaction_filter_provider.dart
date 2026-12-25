import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/features/transactions/domain/transaction_filter.dart';

/// Bộ lọc của tab Giao dịch; màn Ngân sách và Báo cáo cũng đặt bộ lọc này
/// trước khi chuyển sang tab đó.
class TransactionFilterNotifier extends Notifier<TransactionFilter> {
  @override
  TransactionFilter build() => const TransactionFilter();

  void setType(String? type) => state = TransactionFilter(
    type: type,
    walletId: state.walletId,
    query: state.query,
    // Danh mục chỉ thuộc một loại, đổi loại thì danh mục cũ không còn nghĩa.
  );

  void setCategory(String? categoryId) => state = TransactionFilter(
    type: state.type,
    categoryId: categoryId,
    walletId: state.walletId,
    query: state.query,
  );

  void setWallet(String? walletId) => state = TransactionFilter(
    type: state.type,
    categoryId: state.categoryId,
    walletId: walletId,
    query: state.query,
  );

  void setQuery(String query) => state = TransactionFilter(
    type: state.type,
    categoryId: state.categoryId,
    walletId: state.walletId,
    query: query,
  );

  void showOnlyCategory(String categoryId) =>
      state = TransactionFilter(categoryId: categoryId);

  void clear() => state = const TransactionFilter();
}

final transactionFilterProvider =
    NotifierProvider<TransactionFilterNotifier, TransactionFilter>(
      TransactionFilterNotifier.new,
      name: 'transactionFilterProvider',
    );

/// Giao dịch của tháng đang xem sau khi lọc.
final filteredTransactionsProvider = Provider<List<Transaction>>((ref) {
  final filter = ref.watch(transactionFilterProvider);
  final transactions = ref.watch(selectedMonthTransactionsProvider);
  if (filter.isEmpty) return transactions;
  final categoryNames = ref
      .watch(categoryMapProvider)
      .map((id, category) => MapEntry(id, category.name));
  return transactions
      .where((tx) => filter.matches(tx, categoryNames: categoryNames))
      .toList();
}, name: 'filteredTransactionsProvider');
