import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/features/recurring/domain/recurring_schedule.dart';

RecurringTransaction _recurring({
  required DateTime start,
  DateTime? next,
  String frequency = 'monthly',
  bool active = true,
}) => RecurringTransaction(
  id: 'rent',
  type: 'expense',
  amount: 3000000,
  walletId: 'cash',
  categoryId: 'home',
  frequency: frequency,
  startDate: start,
  nextDate: next ?? start,
  active: active,
);

void main() {
  test('Lịch ngày 31 lùi về cuối tháng ngắn rồi trở lại ngày 31', () {
    final recurring = _recurring(start: DateTime(2026, 1, 31));
    expect(dueOccurrences(recurring, DateTime(2026, 4, 30)), <DateTime>[
      DateTime(2026, 1, 31),
      DateTime(2026, 2, 28),
      DateTime(2026, 3, 31),
      DateTime(2026, 4, 30),
    ]);
  });

  test('Hằng tuần và hằng năm, kể cả ngày 29/2', () {
    final weekly = _recurring(
      start: DateTime(2026, 10, 1),
      frequency: 'weekly',
    );
    expect(nextOccurrence(weekly, weekly.nextDate), DateTime(2026, 10, 8));

    final yearly = _recurring(
      start: DateTime(2028, 2, 29),
      frequency: 'yearly',
    );
    expect(nextOccurrence(yearly, yearly.nextDate), DateTime(2029, 2, 28));
  });

  test('Chưa đến hạn hoặc đang tạm dừng thì không ghi gì', () {
    final start = DateTime(2026, 10, 20);
    final today = DateTime(2026, 10, 19);
    expect(dueOccurrences(_recurring(start: start), today), isEmpty);
    expect(
      dueOccurrences(_recurring(start: start, active: false), start),
      isEmpty,
    );
  });

  test('Id giao dịch cố định theo mẫu và ngày', () {
    final tx = transactionForOccurrence(
      _recurring(start: DateTime(2026, 10, 5)),
      DateTime(2026, 10, 5),
      monthStartDay: 25,
      createdAt: DateTime(2026, 10, 6),
    );
    expect(tx.id, 'rent_2026-10-05');
    expect(tx.monthKey, '2026-09');
    expect(tx.recurringId, 'rent');
  });
}
