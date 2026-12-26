/// Repository giao dịch — trung tâm của toàn bộ nghiệp vụ.
///
/// Mỗi thao tác thêm/sửa/xóa là một [WriteBatch] duy nhất để số dư ví, tổng
/// tháng và mục tiêu luôn khớp, kể cả khi ghi offline (ADR-0001).
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/firestore_dates.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';
import 'package:quy_dao/data/repositories/transaction_batch.dart';
import 'package:quy_dao/features/transactions/domain/transaction_effect.dart';

abstract interface class TransactionRepository {
  /// Giao dịch của một tháng, mới nhất trước.
  Stream<List<Transaction>> watchByMonth(String uid, String monthKey);

  /// Lịch sử gửi/rút của một mục tiêu, mới nhất trước.
  Stream<List<Transaction>> watchByGoal(
    String uid,
    String goalId, {
    int limit = 30,
  });

  /// Mọi giao dịch sinh từ một khoản định kỳ hoặc trả góp, mới nhất trước.
  Stream<List<Transaction>> watchByRecurring(String uid, String recurringId);

  /// Các khoản chi lớn nhất của [monthKeys], chỉ đọc [limit] document.
  ///
  /// Khi index chưa được deploy thì đọc mọi khoản chi của kỳ, nên kết quả có
  /// thể nhiều hơn [limit] và chưa sắp xếp.
  Stream<List<Transaction>> watchLargestExpenses(
    String uid,
    List<String> monthKeys, {
    required int limit,
  });

  /// Giao dịch trong khoảng [from, to) để xuất dữ liệu, cũ nhất trước.
  Future<List<Transaction>> getByDateRange(
    String uid, {
    required DateTime from,
    required DateTime to,
  });

  /// Giao dịch [txId] đã có hay chưa. Mạng chậm hoặc mất mạng thì coi như chưa
  /// có; rules sẽ từ chối nếu thật ra máy khác đã ghi.
  Future<bool> exists(String uid, String txId);

  /// Thêm giao dịch. Id rỗng thì tự sinh, có sẵn id thì giữ nguyên (hoàn tác).
  Future<String> addTransaction(String uid, Transaction tx);

  Future<void> updateTransaction(
    String uid,
    Transaction oldTx,
    Transaction newTx,
  );

  Future<void> deleteTransaction(String uid, Transaction tx);
}

Transaction transactionFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
    Transaction.fromJson(<String, dynamic>{
      ...timestampsToIso(doc.data()!, const <String>[
        'date',
        'createdAt',
        'updatedAt',
      ]),
      'id': doc.id,
    }).copyWith(isPending: doc.metadata.hasPendingWrites);

/// Chuyển sang [fallback] nếu [primary] lỗi vì thiếu composite index.
Stream<T> fallbackOnMissingIndex<T>(
  Stream<T> primary,
  Stream<T> Function() fallback,
) async* {
  try {
    // `yield*` đẩy lỗi thẳng cho bên nghe nên không bắt được bằng try/catch.
    await for (final value in primary) {
      yield value;
    }
  } on FirebaseException catch (error) {
    if (error.code != 'failed-precondition') rethrow;
    yield* fallback();
  }
}

class FirestoreTransactionRepository implements TransactionRepository {
  FirestoreTransactionRepository(this._firestore);

  static const Duration _existenceCheckTimeout = Duration(milliseconds: 800);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _transactions(String uid) =>
      _firestore.collection(FirestorePaths.transactionsCollection(uid));

  @override
  Stream<List<Transaction>> watchByMonth(String uid, String monthKey) => _watch(
    _transactions(
      uid,
    ).where('monthKey', isEqualTo: monthKey).orderBy('date', descending: true),
  );

  @override
  Stream<List<Transaction>> watchByGoal(
    String uid,
    String goalId, {
    int limit = 30,
  }) => _watch(
    _transactions(uid)
        .where('goalId', isEqualTo: goalId)
        .orderBy('date', descending: true)
        .limit(limit),
  );

  // Sắp xếp phía client để không cần thêm composite index; mỗi khoản chỉ có
  // một vài chục lần trả.
  @override
  Stream<List<Transaction>> watchByRecurring(String uid, String recurringId) =>
      _watch(
        _transactions(uid).where('recurringId', isEqualTo: recurringId),
      ).map(
        (transactions) =>
            transactions..sort((a, b) => b.date.compareTo(a.date)),
      );

  @override
  Stream<List<Transaction>> watchLargestExpenses(
    String uid,
    List<String> monthKeys, {
    required int limit,
  }) {
    final expenses = _transactions(uid)
        .where('type', isEqualTo: TransactionType.expense)
        .where('monthKey', whereIn: monthKeys);
    return fallbackOnMissingIndex(
      _watch(expenses.orderBy('amount', descending: true).limit(limit)),
      () => _watch(expenses),
    );
  }

  // includeMetadataChanges để biểu tượng "chờ đồng bộ" biến mất ngay khi máy
  // chủ xác nhận.
  Stream<List<Transaction>> _watch(Query<Map<String, dynamic>> query) => query
      .snapshots(includeMetadataChanges: true)
      .map((snapshot) => snapshot.docs.map(transactionFromDoc).toList());

  @override
  Future<List<Transaction>> getByDateRange(
    String uid, {
    required DateTime from,
    required DateTime to,
  }) async {
    final snapshot = await _transactions(uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('date', isLessThan: Timestamp.fromDate(to))
        .orderBy('date')
        .get();
    return snapshot.docs.map(transactionFromDoc).toList();
  }

  @override
  Future<bool> exists(String uid, String txId) async {
    try {
      final doc = await _transactions(
        uid,
      ).doc(txId).get().timeout(_existenceCheckTimeout);
      return doc.exists;
    } on TimeoutException {
      return false;
    } on FirebaseException {
      return false;
    }
  }

  @override
  Future<String> addTransaction(String uid, Transaction tx) async {
    final ref = _transactions(uid).doc(tx.id.isEmpty ? null : tx.id);
    final batch = _firestore.batch()..set(ref, transactionToFirestore(tx));
    await _commit(uid, batch, TransactionEffect.of(added: tx));
    return ref.id;
  }

  @override
  Future<void> updateTransaction(
    String uid,
    Transaction oldTx,
    Transaction newTx,
  ) {
    final ref = _transactions(uid).doc(oldTx.id);
    final batch = _firestore.batch()..set(ref, transactionToFirestore(newTx));
    return _commit(
      uid,
      batch,
      TransactionEffect.of(added: newTx, removed: oldTx),
    );
  }

  @override
  Future<void> deleteTransaction(String uid, Transaction tx) {
    final batch = _firestore.batch()..delete(_transactions(uid).doc(tx.id));
    return _commit(uid, batch, TransactionEffect.of(removed: tx));
  }

  Future<void> _commit(String uid, WriteBatch batch, TransactionEffect effect) {
    writeTransactionEffect(batch, _firestore, uid, effect);
    return commitOfflineFirst(batch.commit());
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => FirestoreTransactionRepository(ref.watch(firestoreProvider)),
  name: 'transactionRepositoryProvider',
);

/// Giao dịch theo tháng của người dùng hiện tại.
final transactionsStreamProvider = StreamProvider.autoDispose
    .family<List<Transaction>, String>((ref, monthKey) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(const <Transaction>[]);
      return ref
          .watch(transactionRepositoryProvider)
          .watchByMonth(uid, monthKey);
    }, name: 'transactionsStreamProvider');

/// Lịch sử gửi/rút của một mục tiêu.
final goalTransactionsProvider = StreamProvider.autoDispose
    .family<List<Transaction>, ({String goalId, int limit})>((ref, args) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(const <Transaction>[]);
      return ref
          .watch(transactionRepositoryProvider)
          .watchByGoal(uid, args.goalId, limit: args.limit);
    }, name: 'goalTransactionsProvider');
