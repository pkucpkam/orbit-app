/// Repository tổng hợp tháng (`monthSummaries`).
library;

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/month_summary.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/firestore_dates.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/transactions/domain/transaction_effect.dart';

abstract interface class MonthSummaryRepository {
  /// Tổng hợp của mọi tháng theo `monthKey`. Mỗi năm chỉ thêm 12 document nên
  /// nghe cả collection vẫn rẻ, đổi lại streak và báo cáo dùng chung một nguồn.
  Stream<Map<String, MonthSummary>> watchAll(String uid);

  /// Ghi nhận "hôm nay không chi" để giữ streak (MOT-1).
  Future<void> recordLoggedDay(String uid, String monthKey, DateTime day);

  /// Tính lại `monthKey` của mọi giao dịch và toàn bộ tổng tháng theo
  /// [monthStartDay], đồng thời lưu ngày này vào hồ sơ.
  ///
  /// Đọc thẳng từ máy chủ nên cần có mạng: cache thiếu dữ liệu sẽ làm sai tổng.
  Future<void> rebuild(String uid, {required int monthStartDay});
}

const String _legacyCategoryPrefix = 'byCategory.';

/// Mỗi batch tối đa 500 thao tác, chừa khoảng an toàn.
const int _maxBatchOperations = 400;

class FirestoreMonthSummaryRepository implements MonthSummaryRepository {
  FirestoreMonthSummaryRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _summaries(String uid) =>
      _firestore.collection(FirestorePaths.monthSummariesCollection(uid));

  @override
  Stream<Map<String, MonthSummary>> watchAll(String uid) =>
      _summaries(uid).snapshots().map(_toSummaries);

  @override
  Future<void> recordLoggedDay(String uid, String monthKey, DateTime day) =>
      commitOfflineFirst(
        _summaries(uid).doc(monthKey).set(<String, dynamic>{
          'loggedDays': FieldValue.arrayUnion(<String>[dayKeyFor(day)]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)),
      );

  @override
  Future<void> rebuild(String uid, {required int monthStartDay}) async {
    const fromServer = GetOptions(source: Source.server);
    final transactions = await _firestore
        .collection(FirestorePaths.transactionsCollection(uid))
        .get(fromServer);
    final oldSummaries = await _summaries(uid).get(fromServer);

    final effect = TransactionEffect();
    var batch = _firestore.batch();
    var operations = 0;
    for (final doc in transactions.docs) {
      final tx = transactionFromDoc(doc);
      final monthKey = monthKeyFor(tx.date, monthStartDay);
      effect.add(tx.copyWith(monthKey: monthKey));
      if (monthKey == tx.monthKey) continue;

      batch.update(doc.reference, <String, dynamic>{'monthKey': monthKey});
      operations++;
      if (operations == _maxBatchOperations) {
        await batch.commit();
        batch = _firestore.batch();
        operations = 0;
      }
    }
    await batch.commit();

    // Ngày "không chi" không có giao dịch nên phải giữ lại từ tổng hợp cũ.
    for (final summary in _toSummaries(oldSummaries).values) {
      for (final day in summary.loggedDays) {
        final monthKey = monthKeyFor(DateTime.parse(day), monthStartDay);
        effect.monthDelta(monthKey).loggedDays.add(day);
      }
    }

    final summaryBatch = _firestore.batch();
    for (final doc in oldSummaries.docs) {
      if (effect.months.containsKey(doc.id)) continue;
      summaryBatch.delete(doc.reference);
    }
    effect.months.forEach((monthKey, delta) {
      summaryBatch.set(_summaries(uid).doc(monthKey), <String, dynamic>{
        'totalIncome': delta.income,
        'totalExpense': delta.expense,
        'totalSaved': delta.saved,
        'byCategory': delta.byCategory,
        'loggedDays': delta.loggedDays.toList()..sort(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    summaryBatch.update(
      _firestore.doc(FirestorePaths.userDoc(uid)),
      <String, dynamic>{'monthStartDay': monthStartDay},
    );
    await summaryBatch.commit();
  }

  static Map<String, MonthSummary> _toSummaries(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) => <String, MonthSummary>{
    for (final doc in snapshot.docs) doc.id: _fromDoc(doc),
  };

  static MonthSummary _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return MonthSummary.fromJson(<String, dynamic>{
      ...timestampsToIso(data, const <String>['updatedAt']),
      'monthKey': doc.id,
      'byCategory': _readCategoryTotals(data),
    });
  }

  /// Bản app đầu tiên ghi nhầm tổng danh mục vào field tên `byCategory.{id}`.
  /// Cộng cả hai dạng để số liệu cũ vẫn đúng; [rebuild] sẽ dọn hẳn dạng cũ.
  static Map<String, int> _readCategoryTotals(Map<String, dynamic> data) {
    final totals = <String, int>{};
    void add(String id, Object? amount) {
      if (amount is num) totals[id] = (totals[id] ?? 0) + amount.toInt();
    }

    if (data['byCategory'] case final Map<dynamic, dynamic> byCategory) {
      byCategory.forEach((id, amount) => add('$id', amount));
    }
    data.forEach((key, amount) {
      if (key.startsWith(_legacyCategoryPrefix)) {
        add(key.substring(_legacyCategoryPrefix.length), amount);
      }
    });
    return totals;
  }
}

final monthSummaryRepositoryProvider = Provider<MonthSummaryRepository>(
  (ref) => FirestoreMonthSummaryRepository(ref.watch(firestoreProvider)),
  name: 'monthSummaryRepositoryProvider',
);

final monthSummariesStreamProvider =
    StreamProvider.autoDispose<Map<String, MonthSummary>>((ref) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(const <String, MonthSummary>{});
      return ref.watch(monthSummaryRepositoryProvider).watchAll(uid);
    }, name: 'monthSummariesStreamProvider');
