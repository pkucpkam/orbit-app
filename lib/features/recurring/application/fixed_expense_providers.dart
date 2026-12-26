import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/recurring/application/installment_providers.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';
import 'package:quy_dao/features/transactions/application/transaction_actions.dart';

/// Khoản chi cố định của tháng đang xem.
final fixedExpenseItemsProvider = Provider.autoDispose<List<FixedExpenseItem>>(
  (ref) => fixedExpenseItems(
    recurring:
        ref.watch(recurringStreamProvider).value ??
        const <RecurringTransaction>[],
    monthTransactions: ref.watch(selectedMonthTransactionsProvider),
    monthKey: ref.watch(selectedMonthKeyProvider),
    monthStartDay: ref.watch(monthStartDayProvider),
    installments: ref.watch(installmentsProvider),
  ),
  name: 'fixedExpenseItemsProvider',
);

/// Kỳ này đã có giao dịch nhưng người dùng đã dời nó sang tháng khác.
class FixedExpenseAlreadyPaidException implements Exception {
  const FixedExpenseAlreadyPaidException();
}

/// Tick khoản cố định: trừ tiền ví bằng một giao dịch chi thông thường.
class FixedExpenseActions {
  FixedExpenseActions(this._ref);

  final Ref _ref;

  Future<Transaction> pay(
    FixedExpenseItem item,
    String monthKey, {
    int? amount,
  }) async {
    final payment = paymentFor(
      item,
      monthKey: monthKey,
      monthStartDay: _ref.read(monthStartDayProvider),
      now: DateTime.now(),
      amount: amount,
    );
    final uid = _ref.read(currentUidProvider);
    if (uid != null &&
        await _ref
            .read(transactionRepositoryProvider)
            .exists(uid, payment.id)) {
      throw const FixedExpenseAlreadyPaidException();
    }
    await _ref
        .read(transactionActionsProvider)
        .save(payment, shouldRememberChoices: false);
    return payment;
  }
}

final fixedExpenseActionsProvider = Provider<FixedExpenseActions>(
  FixedExpenseActions.new,
  name: 'fixedExpenseActionsProvider',
);
