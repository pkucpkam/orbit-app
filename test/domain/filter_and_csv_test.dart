import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/transactions/domain/transaction_filter.dart';
import 'package:quy_dao/features/transactions/domain/transactions_csv.dart';

Transaction _tx({
  String type = 'expense',
  String note = '',
  String? toWalletId,
  int day = 11,
}) => Transaction(
  id: 'tx',
  type: type,
  amount: 45000,
  walletId: 'cash',
  toWalletId: toWalletId,
  categoryId: 'food',
  note: note,
  date: DateTime(2026, 10, day),
  monthKey: '2026-10',
);

void main() {
  const categoryNames = <String, String>{'food': 'Ăn uống'};

  test('Tìm không dấu theo ghi chú và tên danh mục', () {
    bool matches(String query) => TransactionFilter(
      query: query,
    ).matches(_tx(note: 'Phở Đêm'), categoryNames: categoryNames);
    expect(matches('pho dem'), isTrue);
    expect(matches('an uong'), isTrue);
    expect(matches('xang'), isFalse);
  });

  test('Lọc theo ví gồm cả ví nhận', () {
    const filter = TransactionFilter(walletId: 'bank');
    expect(filter.matches(_tx(type: 'transfer', toWalletId: 'bank')), isTrue);
    expect(filter.matches(_tx()), isFalse);
  });

  test('Nhóm theo ngày và cộng thu trừ chi', () {
    final days = groupByDay(<Transaction>[
      _tx(day: 12, type: 'income'),
      _tx(day: 12, type: 'transfer'),
      _tx(),
    ]);
    expect(days, hasLength(2));
    expect(days.first.netAmount, 45000);
    expect(days.last.netAmount, -45000);
  });

  test('CSV có BOM, thoát dấu phẩy và chặn công thức', () {
    final csv = buildTransactionsCsv(
      <Transaction>[_tx(note: 'Phở, "đặc biệt"'), _tx(note: '=HYPERLINK(1)')],
      categoryNames: categoryNames,
      walletNames: const <String, String>{'cash': 'Tiền mặt'},
      goalNames: const <String, String>{},
    );
    final lines = csv.split('\r\n');
    expect(csv.startsWith('\uFEFF'), isTrue);
    expect(lines, hasLength(3));
    expect(
      lines[1],
      '2026-10-11,Chi,45000,Ăn uống,Tiền mặt,,,"Phở, ""đặc biệt"""',
    );
    expect(lines[2], endsWith("'=HYPERLINK(1)"));
  });

  test('Đọc và rút gọn số tiền', () {
    expect(parseMoney('1.500.000 ₫'), 1500000);
    expect(parseMoney(''), 0);
    expect(formatMoneyCompact(1500000), '1,5tr');
    expect(formatMoneyCompact(-850000), '-850k');
    expect(formatMoneyCompact(2000000000), '2 tỷ');
  });
}
