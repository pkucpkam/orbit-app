import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/transactions/domain/transaction_effect.dart';

Transaction _tx({
  String type = 'expense',
  int amount = 100,
  String walletId = 'cash',
  String? toWalletId,
  String? categoryId,
  String? goalId,
  bool isWithdrawal = false,
  String monthKey = '2026-10',
  DateTime? date,
}) => Transaction(
  id: 'tx',
  type: type,
  amount: amount,
  walletId: walletId,
  toWalletId: toWalletId,
  categoryId: categoryId,
  goalId: goalId,
  isWithdrawal: isWithdrawal,
  date: date ?? DateTime(2026, 10, 11),
  monthKey: monthKey,
);

void main() {
  test('Chi trừ ví và cộng tổng chi theo danh mục', () {
    final effect = TransactionEffect.of(added: _tx(categoryId: 'food'));
    expect(effect.wallets, <String, int>{'cash': -100});
    expect(effect.months['2026-10']!.expense, 100);
    expect(effect.categoryDelta('2026-10', 'food'), 100);
    expect(effect.months['2026-10']!.loggedDays, <String>{'2026-10-11'});
  });

  test('Chuyển ví không tính vào thu hay chi', () {
    final effect = TransactionEffect.of(
      added: _tx(type: 'transfer', toWalletId: 'bank'),
    );
    expect(effect.wallets, <String, int>{'cash': -100, 'bank': 100});
    expect(effect.months['2026-10']!.income, 0);
    expect(effect.months['2026-10']!.expense, 0);
  });

  test('Rút tiết kiệm đảo dấu so với gửi', () {
    final effect = TransactionEffect.of(
      added: _tx(type: 'saving', goalId: 'trip', isWithdrawal: true),
    );
    expect(effect.wallets, <String, int>{'cash': 100});
    expect(effect.goals, <String, int>{'trip': -100});
    expect(effect.months['2026-10']!.saved, -100);
  });

  test('Sửa giao dịch gộp hoàn tác bản cũ và áp dụng bản mới', () {
    final effect = TransactionEffect.of(
      removed: _tx(amount: 300, categoryId: 'food'),
      added: _tx(amount: 100, categoryId: 'fun', monthKey: '2026-11'),
    );
    expect(effect.wallets, <String, int>{'cash': 200});
    expect(effect.categoryDelta('2026-10', 'food'), -300);
    expect(effect.categoryDelta('2026-11', 'fun'), 100);
  });

  test('Xóa giao dịch hoàn lại đủ và không ghi thêm ngày', () {
    final effect = TransactionEffect.of(removed: _tx());
    expect(effect.wallets, <String, int>{'cash': 100});
    expect(effect.months['2026-10']!.loggedDays, isEmpty);
  });
}
