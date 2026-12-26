import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/transactions/application/transaction_actions.dart';

/// Xóa [transaction] rồi mời hoàn tác. Lỗi được ném ra để nơi gọi báo đúng chỗ
/// người dùng đang nhìn (trong sheet hoặc thanh thông báo).
Future<void> deleteTransactionWithUndo(
  ScaffoldMessengerState messenger,
  TransactionActions actions,
  Transaction transaction,
) async {
  await actions.delete(transaction);
  showUndoNotice(
    messenger,
    AppStrings.transactionDeleted,
    onUndo: () => actions.restore(transaction),
  );
}
