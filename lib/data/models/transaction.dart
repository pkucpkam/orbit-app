import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

@freezed
abstract class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String type, // 'income', 'expense', 'transfer', 'saving'
    required int amount,
    required String walletId,
    String? toWalletId,
    String? categoryId,
    String? goalId,
    @Default('') String note,
    required DateTime date,
    required String monthKey,
    String? recurringId,

    /// `true` khi giao dịch `saving` là rút tiền từ mục tiêu về ví.
    @Default(false) bool isWithdrawal,

    /// Đang chờ đồng bộ lên máy chủ; chỉ tồn tại phía client, không lưu.
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(false)
    bool isPending,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}
