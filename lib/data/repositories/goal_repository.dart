/// Repository mục tiêu tiết kiệm.
///
/// `savedAmount` chỉ thay đổi qua batch của giao dịch `saving`, trừ số tiền đã
/// có sẵn được nhập lúc tạo mục tiêu.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/firestore_dates.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';

abstract interface class GoalRepository {
  /// Mọi mục tiêu, kể cả đã hoàn thành hoặc lưu trữ, mới tạo trước.
  Stream<List<SavingGoal>> watchAllGoals(String uid);

  Future<String> createGoal(String uid, SavingGoal goal);

  /// Cập nhật thông tin và trạng thái, không đụng tới `savedAmount`.
  Future<void> updateGoal(String uid, SavingGoal goal);

  /// Ghi nhận cột mốc mới và trạng thái sau khi số tiền đã gom thay đổi.
  Future<void> updateProgress(
    String uid,
    String goalId, {
    required String status,
    List<int> newMilestones = const <int>[],
    DateTime? completedAt,
  });

  Future<void> setStatus(String uid, String goalId, String status);
}

class FirestoreGoalRepository implements GoalRepository {
  FirestoreGoalRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _goals(String uid) =>
      _firestore.collection(FirestorePaths.goalsCollection(uid));

  @override
  Stream<List<SavingGoal>> watchAllGoals(String uid) =>
      _goals(uid).snapshots().map(
        (snapshot) =>
            snapshot.docs.map(_fromDoc).toList()
              ..sort((a, b) => b.startDate.compareTo(a.startDate)),
      );

  @override
  Future<String> createGoal(String uid, SavingGoal goal) async {
    final ref = _goals(uid).doc(goal.id.isEmpty ? null : goal.id);
    await commitOfflineFirst(
      ref.set(<String, dynamic>{
        ..._editableFields(goal),
        'savedAmount': goal.savedAmount,
        'startDate': Timestamp.fromDate(goal.startDate),
      }),
    );
    return ref.id;
  }

  @override
  Future<void> updateGoal(String uid, SavingGoal goal) => commitOfflineFirst(
    _goals(uid).doc(goal.id).update(<String, dynamic>{
      ..._editableFields(goal),
      if (goal.completedAt == null) 'completedAt': FieldValue.delete(),
    }),
  );

  @override
  Future<void> updateProgress(
    String uid,
    String goalId, {
    required String status,
    List<int> newMilestones = const <int>[],
    DateTime? completedAt,
  }) => commitOfflineFirst(
    _goals(uid).doc(goalId).update(<String, dynamic>{
      'status': status,
      if (newMilestones.isNotEmpty)
        'milestonesReached': FieldValue.arrayUnion(newMilestones),
      if (completedAt != null)
        'completedAt': Timestamp.fromDate(completedAt)
      else if (status == GoalStatus.active)
        'completedAt': FieldValue.delete(),
    }),
  );

  @override
  Future<void> setStatus(String uid, String goalId, String status) =>
      commitOfflineFirst(
        _goals(uid).doc(goalId).update(<String, dynamic>{'status': status}),
      );

  static SavingGoal _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      SavingGoal.fromJson(<String, dynamic>{
        ...timestampsToIso(doc.data()!, const <String>[
          'startDate',
          'targetDate',
          'completedAt',
        ]),
        'id': doc.id,
      });

  static Map<String, dynamic> _editableFields(SavingGoal goal) =>
      <String, dynamic>{
        'name': goal.name,
        'targetAmount': goal.targetAmount,
        'targetDate': Timestamp.fromDate(goal.targetDate),
        'icon': goal.icon,
        'colorToken': goal.colorToken,
        'status': goal.status,
        'milestonesReached': goal.milestonesReached,
        if (goal.completedAt != null)
          'completedAt': Timestamp.fromDate(goal.completedAt!),
      };
}

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => FirestoreGoalRepository(ref.watch(firestoreProvider)),
  name: 'goalRepositoryProvider',
);

final allGoalsStreamProvider = StreamProvider.autoDispose<List<SavingGoal>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <SavingGoal>[]);
  return ref.watch(goalRepositoryProvider).watchAllGoals(uid);
}, name: 'allGoalsStreamProvider');
