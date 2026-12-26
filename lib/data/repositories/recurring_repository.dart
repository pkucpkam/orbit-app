/// Repository mẫu giao dịch định kỳ (TXN-5).
library;

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/firestore_dates.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';
import 'package:quy_dao/data/repositories/transaction_batch.dart';
import 'package:quy_dao/features/transactions/domain/transaction_effect.dart';

abstract interface class RecurringRepository {
  /// Mọi mẫu định kỳ, kỳ gần nhất trước.
  Stream<List<RecurringTransaction>> watchAll(String uid);

  Future<void> save(String uid, RecurringTransaction recurring);

  /// Xóa mẫu; các giao dịch đã sinh trước đó được giữ nguyên.
  Future<void> delete(String uid, String recurringId);

  /// Ghi giao dịch của một kỳ và dời mẫu sang [nextDate] trong cùng batch.
  /// Kỳ đã có giao dịch thì chỉ dời lịch, không cộng trừ số dư lần nữa.
  Future<void> postOccurrence(
    String uid, {
    required Transaction transaction,
    required DateTime nextDate,
  });
}

class FirestoreRecurringRepository implements RecurringRepository {
  FirestoreRecurringRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _recurring(String uid) =>
      _firestore.collection(FirestorePaths.recurringCollection(uid));

  @override
  Stream<List<RecurringTransaction>> watchAll(String uid) =>
      _recurring(uid).snapshots().map(
        (snapshot) =>
            snapshot.docs.map(_fromDoc).toList()
              ..sort((a, b) => a.nextDate.compareTo(b.nextDate)),
      );

  @override
  Future<void> save(String uid, RecurringTransaction recurring) {
    final ref = _recurring(uid).doc(recurring.id.isEmpty ? null : recurring.id);
    return commitOfflineFirst(ref.set(_toFirestore(recurring)));
  }

  @override
  Future<void> delete(String uid, String recurringId) =>
      commitOfflineFirst(_recurring(uid).doc(recurringId).delete());

  @override
  Future<void> postOccurrence(
    String uid, {
    required Transaction transaction,
    required DateTime nextDate,
  }) async {
    final transactionRef = _firestore.doc(
      FirestorePaths.transactionDoc(uid, transaction.id),
    );
    final batch = _firestore.batch()
      ..update(_recurring(uid).doc(transaction.recurringId), <String, dynamic>{
        'nextDate': Timestamp.fromDate(nextDate),
      });
    if (!await _exists(transactionRef)) {
      batch.set(transactionRef, transactionToFirestore(transaction));
      writeTransactionEffect(
        batch,
        _firestore,
        uid,
        TransactionEffect.of(added: transaction),
      );
    }
    await commitOfflineFirst(batch.commit());
  }

  /// Lúc offline, đọc một doc chưa có trong cache sẽ báo lỗi; khi đó coi như
  /// chưa có. Nếu máy khác đã ghi kỳ này, rules sẽ từ chối batch khi đồng bộ.
  Future<bool> _exists(DocumentReference<Map<String, dynamic>> ref) async {
    try {
      return (await ref.get()).exists;
    } on FirebaseException {
      return false;
    }
  }

  static RecurringTransaction _fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => RecurringTransaction.fromJson(<String, dynamic>{
    ...timestampsToIso(doc.data()!, const <String>['startDate', 'nextDate']),
    'id': doc.id,
  });

  static Map<String, dynamic> _toFirestore(RecurringTransaction recurring) =>
      <String, dynamic>{
        'type': recurring.type,
        'amount': recurring.amount,
        'walletId': recurring.walletId,
        'categoryId': recurring.categoryId,
        'note': recurring.note,
        'frequency': recurring.frequency,
        'startDate': Timestamp.fromDate(recurring.startDate),
        'nextDate': Timestamp.fromDate(recurring.nextDate),
        'active': recurring.active,
        'dueDay': ?recurring.dueDay,
        if (recurring.isVariableAmount) 'isVariableAmount': true,
        'installmentTotal': ?recurring.installmentTotal,
        if (recurring.installmentPaidBefore > 0)
          'installmentPaidBefore': recurring.installmentPaidBefore,
      };
}

final recurringRepositoryProvider = Provider<RecurringRepository>(
  (ref) => FirestoreRecurringRepository(ref.watch(firestoreProvider)),
  name: 'recurringRepositoryProvider',
);

final recurringStreamProvider =
    StreamProvider.autoDispose<List<RecurringTransaction>>((ref) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(const <RecurringTransaction>[]);
      return ref.watch(recurringRepositoryProvider).watchAll(uid);
    }, name: 'recurringStreamProvider');
