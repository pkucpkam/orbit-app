import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/recurring/domain/installment.dart';

/// Một dòng trong danh sách khoản chi cố định của tháng.
///
/// [payment] là giao dịch đã trừ tiền, `null` nghĩa là chưa chi. [amountDue] là
/// số dự kiến trả kỳ này, nhỏ hơn mức hằng tháng ở kỳ cuối của khoản trả góp.
typedef FixedExpenseItem = ({
  RecurringTransaction expense,
  DateTime dueDate,
  int amountDue,
  Transaction? payment,
});

/// Khoản cố định chờ người dùng tick, khác với mẫu định kỳ app tự ghi.
bool isFixedExpense(RecurringTransaction recurring) => recurring.dueDay != null;

/// Ngày đến hạn [dueDay] nằm trong chu kỳ [monthKey].
///
/// Chu kỳ bắt đầu ngày 25 thì hạn ngày 5 rơi vào tháng dương lịch kế tiếp.
DateTime dueDateInCycle(String monthKey, int monthStartDay, int dueDay) {
  final month = monthOf(monthKey);
  final monthOffset = dueDay >= monthStartDay ? 0 : 1;
  return clampedDate(month.year, month.month + monthOffset, dueDay);
}

/// Các khoản cố định của chu kỳ [monthKey], hạn gần nhất trước.
///
/// Trạng thái đã chi suy ra từ giao dịch thật thay vì lưu cờ riêng, nên xóa
/// giao dịch ở màn khác thì dấu tick cũng tự mất.
///
/// Khoản trả góp dừng ở kỳ cuối theo [installments]; chưa có tiến độ (đang tải)
/// thì chưa liệt kê.
List<FixedExpenseItem> fixedExpenseItems({
  required Iterable<RecurringTransaction> recurring,
  required Iterable<Transaction> monthTransactions,
  required String monthKey,
  required int monthStartDay,
  Iterable<InstallmentProgress> installments = const <InstallmentProgress>[],
}) {
  final progressById = <String, InstallmentProgress>{
    for (final progress in installments) progress.plan.id: progress,
  };
  final payments = <String, Transaction>{
    for (final tx in monthTransactions) ?tx.recurringId: tx,
  };
  final items = <FixedExpenseItem>[];
  for (final expense in recurring.where(isFixedExpense)) {
    final dueDate = dueDateInCycle(monthKey, monthStartDay, expense.dueDay!);
    final payment = payments[expense.id];
    if (payment == null && dueDate.isBefore(expense.startDate)) continue;
    final amountDue = isInstallment(expense)
        ? progressById[expense.id]?.amountDueIn(monthKey) ?? 0
        : expense.amount;
    if (payment == null && amountDue == 0) continue;
    items.add((
      expense: expense,
      dueDate: dueDate,
      amountDue: amountDue,
      payment: payment,
    ));
  }
  return items..sort((a, b) => a.dueDate.compareTo(b.dueDate));
}

/// Tổng tiền các khoản chưa chi.
int unpaidTotal(Iterable<FixedExpenseItem> items) => items
    .where((item) => item.payment == null)
    .fold(0, (total, item) => total + item.amountDue);

/// Giao dịch chi tạo ra khi tick [item].
///
/// [amount] là số thực trả nếu khác mức dự kiến. Ghi vào thời điểm [now]; nếu đang tick bù cho tháng khác thì ghi vào ngày
/// đến hạn để tiền được tính đúng tháng đó. Id cố định theo kỳ để không trừ
/// tiền hai lần (ADR-0004).
Transaction paymentFor(
  FixedExpenseItem item, {
  required String monthKey,
  required int monthStartDay,
  required DateTime now,
  int? amount,
}) {
  final (:expense, :dueDate, :amountDue, payment: _) = item;
  final isCurrentCycle = monthKeyFor(now, monthStartDay) == monthKey;
  return Transaction(
    id: '${expense.id}_${dayKeyFor(dueDate)}',
    type: expense.type,
    amount: amount ?? amountDue,
    walletId: expense.walletId,
    categoryId: expense.categoryId,
    note: expense.note,
    date: isCurrentCycle ? now : dueDate,
    monthKey: monthKey,
    recurringId: expense.id,
    createdAt: now,
  );
}
