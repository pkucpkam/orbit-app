import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/transaction.dart';

/// Phần thay đổi của một document `monthSummaries`.
class MonthDelta {
  int income = 0;
  int expense = 0;
  int saved = 0;
  final Map<String, int> byCategory = <String, int>{};
  final Set<String> loggedDays = <String>{};
}

/// Tổng tác động của một thao tác lên ví, tháng và mục tiêu tiết kiệm.
///
/// Sửa giao dịch là hoàn tác bản cũ rồi áp dụng bản mới. Gộp hai bước tại đây
/// giúp mỗi document chỉ bị ghi một lần trong batch và dễ kiểm thử.
class TransactionEffect {
  TransactionEffect();

  factory TransactionEffect.of({Transaction? added, Transaction? removed}) {
    final effect = TransactionEffect();
    if (removed != null) effect._apply(removed, -1);
    if (added != null) effect._apply(added, 1);
    return effect;
  }

  final Map<String, int> wallets = <String, int>{};
  final Map<String, int> goals = <String, int>{};
  final Map<String, MonthDelta> months = <String, MonthDelta>{};

  /// Thay đổi chi tiêu của [categoryId] trong tháng [monthKey].
  int categoryDelta(String monthKey, String? categoryId) =>
      months[monthKey]?.byCategory[categoryId] ?? 0;

  /// Cộng dồn thêm tác động của [tx], dùng khi tính lại toàn bộ số liệu.
  void add(Transaction tx) => _apply(tx, 1);

  /// Cộng dồn việc xóa [tx], dùng khi xóa nhiều giao dịch trong một batch.
  void remove(Transaction tx) => _apply(tx, -1);

  MonthDelta monthDelta(String monthKey) =>
      months.putIfAbsent(monthKey, MonthDelta.new);

  void _apply(Transaction tx, int sign) {
    final amount = sign * tx.amount;
    final month = monthDelta(tx.monthKey);
    if (sign > 0) month.loggedDays.add(dayKeyFor(tx.date));

    switch (tx.type) {
      case TransactionType.income:
        _accumulate(wallets, tx.walletId, amount);
        _accumulate(month.byCategory, tx.categoryId, amount);
        month.income += amount;
      case TransactionType.expense:
        _accumulate(wallets, tx.walletId, -amount);
        _accumulate(month.byCategory, tx.categoryId, amount);
        month.expense += amount;
      case TransactionType.transfer:
        _accumulate(wallets, tx.walletId, -amount);
        _accumulate(wallets, tx.toWalletId, amount);
      case TransactionType.saving:
        final savedAmount = tx.isWithdrawal ? -amount : amount;
        _accumulate(wallets, tx.walletId, -savedAmount);
        _accumulate(goals, tx.goalId, savedAmount);
        month.saved += savedAmount;
    }
  }

  static void _accumulate(Map<String, int> totals, String? id, int amount) {
    if (id == null || id.isEmpty) return;
    totals[id] = (totals[id] ?? 0) + amount;
  }
}
