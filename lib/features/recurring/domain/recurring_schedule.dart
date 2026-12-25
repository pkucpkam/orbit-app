import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';

/// Kỳ đầu tiên của lịch bắt đầu từ [start] rơi vào hoặc sau ngày [notBefore].
///
/// Mỗi kỳ luôn tính từ [start] thay vì từ kỳ trước, nhờ vậy lịch ngày 31 vẫn
/// quay lại ngày 31 sau khi đi qua tháng 2.
DateTime occurrenceOnOrAfter({
  required DateTime start,
  required String frequency,
  required DateTime notBefore,
}) {
  var index = 0;
  var occurrence = _occurrenceAt(start, frequency, index);
  while (daysBetween(occurrence, notBefore) > 0) {
    index++;
    occurrence = _occurrenceAt(start, frequency, index);
  }
  return occurrence;
}

/// Các kỳ đến hạn chưa ghi của [recurring], tính đến hết ngày [today].
List<DateTime> dueOccurrences(RecurringTransaction recurring, DateTime today) {
  // Khoản cố định chỉ trừ tiền khi người dùng tick.
  if (!recurring.active || isFixedExpense(recurring)) {
    return const <DateTime>[];
  }
  final due = <DateTime>[];
  var next = recurring.nextDate;
  while (daysBetween(next, today) >= 0) {
    due.add(next);
    next = nextOccurrence(recurring, next);
  }
  return due;
}

/// Kỳ liền sau [occurrence].
DateTime nextOccurrence(RecurringTransaction recurring, DateTime occurrence) =>
    occurrenceOnOrAfter(
      start: recurring.startDate,
      frequency: recurring.frequency,
      notBefore: DateTime(
        occurrence.year,
        occurrence.month,
        occurrence.day + 1,
      ),
    );

/// Giao dịch cho kỳ [occurrence].
///
/// Id cố định theo mẫu và ngày để hai thiết bị cùng mở app không sinh ra hai
/// giao dịch cho cùng một kỳ (xem ADR-0004).
Transaction transactionForOccurrence(
  RecurringTransaction recurring,
  DateTime occurrence, {
  required int monthStartDay,
  required DateTime createdAt,
}) => Transaction(
  id: '${recurring.id}_${dayKeyFor(occurrence)}',
  type: recurring.type,
  amount: recurring.amount,
  walletId: recurring.walletId,
  categoryId: recurring.categoryId,
  note: recurring.note,
  date: occurrence,
  monthKey: monthKeyFor(occurrence, monthStartDay),
  recurringId: recurring.id,
  createdAt: createdAt,
);

DateTime _occurrenceAt(DateTime start, String frequency, int index) =>
    switch (frequency) {
      RecurringFrequency.weekly => DateTime(
        start.year,
        start.month,
        start.day + 7 * index,
      ),
      RecurringFrequency.yearly => clampedDate(
        start.year + index,
        start.month,
        start.day,
      ),
      _ => clampedDate(start.year, start.month + index, start.day),
    };
