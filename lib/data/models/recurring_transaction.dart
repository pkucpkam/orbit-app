import 'package:freezed_annotation/freezed_annotation.dart';

part 'recurring_transaction.freezed.dart';
part 'recurring_transaction.g.dart';

/// Mẫu giao dịch định kỳ (TXN-5): lương, tiền nhà, gói thuê bao...
@freezed
abstract class RecurringTransaction with _$RecurringTransaction {
  const factory RecurringTransaction({
    required String id,
    required String type, // 'income', 'expense'
    required int amount,
    required String walletId,
    required String categoryId,
    @Default('') String note,
    required String frequency, // 'weekly', 'monthly', 'yearly'
    required DateTime startDate,
    required DateTime nextDate,
    @Default(true) bool active,
    int? dueDay, // 1–31: khoản cố định, chờ người dùng tick thay vì tự ghi
    @Default(false) bool isVariableAmount, // hỏi số tiền thực trả khi tick
    int? installmentTotal, // tổng phải trả: khoản cố định là trả góp
    @Default(0) int installmentPaidBefore, // đã trả trước khi theo dõi
  }) = _RecurringTransaction;

  factory RecurringTransaction.fromJson(Map<String, dynamic> json) =>
      _$RecurringTransactionFromJson(json);
}
