import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/file_share_service.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/transactions/domain/transactions_csv.dart';

/// Xuất giao dịch ra file CSV và mở bảng chia sẻ (DATA-1).
class TransactionsExporter {
  TransactionsExporter(this._ref);

  final Ref _ref;

  /// Xuất từ [from] đến hết ngày [to]. Trả về số giao dịch; bằng 0 thì không
  /// mở bảng chia sẻ.
  Future<int> export(
    String uid, {
    required DateTime from,
    required DateTime to,
  }) async {
    final transactions = await _ref
        .read(transactionRepositoryProvider)
        .getByDateRange(
          uid,
          from: DateTime(from.year, from.month, from.day),
          to: DateTime(to.year, to.month, to.day + 1),
        );
    if (transactions.isEmpty) return 0;

    final goals =
        _ref.read(allGoalsStreamProvider).value ?? const <SavingGoal>[];
    final content = buildTransactionsCsv(
      transactions,
      categoryNames: _ref
          .read(categoryMapProvider)
          .map((id, category) => MapEntry(id, category.name)),
      walletNames: _ref
          .read(walletMapProvider)
          .map((id, wallet) => MapEntry(id, wallet.name)),
      goalNames: <String, String>{for (final goal in goals) goal.id: goal.name},
    );
    await _ref
        .read(fileShareServiceProvider)
        .shareCsv(
          fileName: 'orbit_${dayKeyFor(from)}_${dayKeyFor(to)}.csv',
          content: content,
        );
    return transactions.length;
  }
}

final transactionsExporterProvider = Provider<TransactionsExporter>(
  TransactionsExporter.new,
  name: 'transactionsExporterProvider',
);
