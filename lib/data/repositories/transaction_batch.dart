/// Phần ghi batch dùng chung cho giao dịch thường và giao dịch định kỳ.
///
/// Quy tắc #4: doc giao dịch, số dư ví, tổng tháng và mục tiêu luôn nằm trong
/// cùng một [WriteBatch].
library;

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/transactions/domain/transaction_effect.dart';

Map<String, dynamic> transactionToFirestore(Transaction tx) =>
    <String, dynamic>{
      'type': tx.type,
      'amount': tx.amount,
      'walletId': tx.walletId,
      'toWalletId': ?_nonEmpty(tx.toWalletId),
      'categoryId': ?_nonEmpty(tx.categoryId),
      'goalId': ?_nonEmpty(tx.goalId),
      if (tx.isWithdrawal) 'isWithdrawal': true,
      'note': tx.note,
      'date': Timestamp.fromDate(tx.date),
      'monthKey': tx.monthKey,
      'recurringId': ?tx.recurringId,
      'createdAt': tx.createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(tx.createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };

/// Thêm vào [batch] mọi thay đổi số tổng hợp của [effect].
void writeTransactionEffect(
  WriteBatch batch,
  FirebaseFirestore firestore,
  String uid,
  TransactionEffect effect,
) {
  effect.wallets.forEach((walletId, delta) {
    if (delta == 0) return;
    batch.update(
      firestore.doc(FirestorePaths.walletDoc(uid, walletId)),
      <String, dynamic>{'balance': FieldValue.increment(delta)},
    );
  });

  effect.goals.forEach((goalId, delta) {
    if (delta == 0) return;
    batch.update(
      firestore.doc(FirestorePaths.goalDoc(uid, goalId)),
      <String, dynamic>{'savedAmount': FieldValue.increment(delta)},
    );
  });

  effect.months.forEach((monthKey, delta) {
    batch.set(
      firestore.doc(FirestorePaths.monthSummaryDoc(uid, monthKey)),
      _monthDeltaToFirestore(delta),
      SetOptions(merge: true),
    );
  });
}

Map<String, dynamic> _monthDeltaToFirestore(MonthDelta delta) {
  final byCategory = <String, dynamic>{
    for (final MapEntry(key: id, value: amount) in delta.byCategory.entries)
      if (amount != 0) id: FieldValue.increment(amount),
  };
  return <String, dynamic>{
    if (delta.income != 0) 'totalIncome': FieldValue.increment(delta.income),
    if (delta.expense != 0) 'totalExpense': FieldValue.increment(delta.expense),
    if (delta.saved != 0) 'totalSaved': FieldValue.increment(delta.saved),
    // Phải là map lồng nhau: `set(merge: true)` coi khóa 'byCategory.x' là tên
    // field có dấu chấm chứ không phải đường dẫn vào map.
    if (byCategory.isNotEmpty) 'byCategory': byCategory,
    if (delta.loggedDays.isNotEmpty)
      'loggedDays': FieldValue.arrayUnion(delta.loggedDays.toList()),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

String? _nonEmpty(String? value) =>
    value == null || value.isEmpty ? null : value;
