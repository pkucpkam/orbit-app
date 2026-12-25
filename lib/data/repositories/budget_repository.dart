/// Repository dự tính ngân sách theo tháng.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/budget.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';

abstract interface class BudgetRepository {
  Stream<List<Budget>> watchByMonth(String uid, String monthKey);

  /// Tạo hoặc ghi đè; id cố định nên không bao giờ sinh trùng.
  Future<void> saveBudget(String uid, Budget budget);

  /// Chép dự tính sang tháng mới, giữ nguyên những danh mục tháng mới đã đặt.
  /// Trả về số dự tính đã chép.
  Future<int> copyFromPreviousMonth(
    String uid, {
    required String fromMonthKey,
    required String toMonthKey,
  });

  Future<void> deleteBudget(
    String uid, {
    required String monthKey,
    required String categoryId,
  });
}

class FirestoreBudgetRepository implements BudgetRepository {
  FirestoreBudgetRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Query<Map<String, dynamic>> _byMonth(String uid, String monthKey) =>
      _firestore
          .collection(FirestorePaths.budgetsCollection(uid))
          .where('monthKey', isEqualTo: monthKey);

  DocumentReference<Map<String, dynamic>> _budget(
    String uid,
    String monthKey,
    String categoryId,
  ) => _firestore.doc(
    FirestorePaths.budgetDoc(uid, monthKey: monthKey, categoryId: categoryId),
  );

  @override
  Stream<List<Budget>> watchByMonth(String uid, String monthKey) =>
      _byMonth(uid, monthKey).snapshots().map(_toBudgets);

  @override
  Future<void> saveBudget(String uid, Budget budget) => commitOfflineFirst(
    _budget(uid, budget.monthKey, budget.categoryId).set(budget.toJson()),
  );

  @override
  Future<int> copyFromPreviousMonth(
    String uid, {
    required String fromMonthKey,
    required String toMonthKey,
  }) async {
    final previous = _toBudgets(await _byMonth(uid, fromMonthKey).get());
    final current = _toBudgets(await _byMonth(uid, toMonthKey).get());
    final plannedIds = current.map((budget) => budget.categoryId).toSet();
    final missing = previous
        .where((budget) => !plannedIds.contains(budget.categoryId))
        .toList();
    if (missing.isEmpty) return 0;

    final batch = _firestore.batch();
    for (final budget in missing) {
      batch.set(
        _budget(uid, toMonthKey, budget.categoryId),
        budget.copyWith(monthKey: toMonthKey).toJson(),
      );
    }
    await commitOfflineFirst(batch.commit());
    return missing.length;
  }

  @override
  Future<void> deleteBudget(
    String uid, {
    required String monthKey,
    required String categoryId,
  }) => commitOfflineFirst(_budget(uid, monthKey, categoryId).delete());

  static List<Budget> _toBudgets(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) => snapshot.docs.map((doc) => Budget.fromJson(doc.data())).toList();
}

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => FirestoreBudgetRepository(ref.watch(firestoreProvider)),
  name: 'budgetRepositoryProvider',
);

final budgetsStreamProvider = StreamProvider.autoDispose
    .family<List<Budget>, String>((ref, monthKey) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(const <Budget>[]);
      return ref.watch(budgetRepositoryProvider).watchByMonth(uid, monthKey);
    }, name: 'budgetsStreamProvider');
