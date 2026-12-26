import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';
import 'package:quy_dao/features/recurring/domain/installment.dart';

final RecurringTransaction _phone = RecurringTransaction(
  id: 'phone',
  type: 'expense',
  amount: 1500,
  walletId: 'cash',
  categoryId: 'shopping',
  frequency: 'monthly',
  startDate: DateTime(2026, 10),
  nextDate: DateTime(2026, 10),
  dueDay: 5,
  installmentTotal: 10000,
  installmentPaidBefore: 4000,
);

Transaction _payment(String monthKey, int amount, {String type = 'expense'}) =>
    Transaction(
      id: '$monthKey-$amount',
      type: type,
      amount: amount,
      walletId: 'cash',
      date: DateTime(2026, 10, 5),
      monthKey: monthKey,
      recurringId: 'phone',
    );

InstallmentProgress _progress(
  List<Transaction> payments, {
  RecurringTransaction? plan,
  int monthStartDay = 1,
}) => InstallmentProgress.of(
  plan ?? _phone,
  payments: payments,
  currentMonthKey: '2026-10',
  monthStartDay: monthStartDay,
);

List<FixedExpenseItem> _itemsIn(
  String monthKey,
  InstallmentProgress progress, {
  List<Transaction> transactions = const <Transaction>[],
}) => fixedExpenseItems(
  recurring: <RecurringTransaction>[progress.plan],
  monthTransactions: transactions,
  monthKey: monthKey,
  monthStartDay: 1,
  installments: <InstallmentProgress>[progress],
);

void main() {
  test('Chưa trả kỳ này: tính phần trả từ trước và làm tròn lên số kỳ', () {
    final progress = _progress(const <Transaction>[]);
    expect(progress.percent, 40);
    expect(progress.remaining, 6000);
    expect(progress.remainingPeriods, 4);
    expect(progress.nextDueDate, DateTime(2026, 10, 5));
    expect(progress.finalDueDate, DateTime(2027, 1, 5));
  });

  test('Trả kỳ này rồi thì hạn dời sang tháng sau, kỳ cuối giữ nguyên', () {
    final progress = _progress(<Transaction>[_payment('2026-10', 1500)]);
    expect(progress.percent, 55);
    expect(progress.nextDueDate, DateTime(2026, 11, 5));
    expect(progress.finalDueDate, DateTime(2027, 1, 5));
  });

  test('Trả thêm thì kết thúc sớm hơn, kỳ cuối chỉ thu phần còn thiếu', () {
    final progress = _progress(<Transaction>[_payment('2026-10', 3500)]);
    expect(progress.remaining, 2500);
    expect(progress.finalDueDate, DateTime(2026, 12, 5));
    expect(progress.amountDueIn('2026-11'), 1500);
    expect(progress.amountDueIn('2026-12'), 1000);
    expect(progress.amountDueIn('2027-01'), 0);
  });

  test('Chỉ khoản chi mới tính vào tiến độ', () {
    final progress = _progress(<Transaction>[
      _payment('2026-10', 1500, type: 'income'),
    ]);
    expect(progress.paid, 4000);
    expect(progress.nextDueDate, DateTime(2026, 10, 5));
  });

  test('Trả đủ hoặc dư thì là 100% và không còn hạn', () {
    final progress = _progress(<Transaction>[_payment('2026-10', 7000)]);
    expect(progress.isPaidOff, isTrue);
    expect(progress.percent, 100);
    expect(progress.remaining, 0);
    expect(progress.nextDueDate, isNull);
    expect(progress.finalDueDate, isNull);
  });

  test('Tháng bắt đầu ngày 25 thì hạn ngày 5 rơi vào tháng dương lịch sau', () {
    final progress = _progress(const <Transaction>[], monthStartDay: 25);
    expect(progress.nextDueDate, DateTime(2026, 11, 5));
  });

  test('Danh sách tháng dừng sau kỳ cuối và dành đúng số tiền kỳ cuối', () {
    final payment = _payment('2026-10', 3500);
    final progress = _progress(<Transaction>[payment]);
    expect(
      _itemsIn('2026-10', progress, transactions: [payment]).single.payment,
      payment,
    );
    final last = _itemsIn('2026-12', progress);
    expect(unpaidTotal(last), 1000);
    expect(
      paymentFor(
        last.single,
        monthKey: '2026-12',
        monthStartDay: 1,
        now: DateTime(2026, 12, 4),
      ).amount,
      1000,
    );
    expect(_itemsIn('2027-01', progress), isEmpty);
  });

  test('Chưa tải xong tiến độ thì chưa liệt kê khoản trả góp', () {
    final items = fixedExpenseItems(
      recurring: <RecurringTransaction>[_phone],
      monthTransactions: const <Transaction>[],
      monthKey: '2026-10',
      monthStartDay: 1,
    );
    expect(items, isEmpty);
  });
}
