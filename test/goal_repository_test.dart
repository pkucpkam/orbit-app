import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';

void main() {
  group('FirestoreGoalRepository Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FirestoreGoalRepository goalRepo;
    const uid = 'test_goal_uid';

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      goalRepo = FirestoreGoalRepository(fakeFirestore);
    });

    test('createGoal, updateProgress và setStatus', () async {
      final goal = SavingGoal(
        id: '',
        name: 'Quỹ khẩn cấp',
        targetAmount: 50000000,
        savedAmount: 0,
        startDate: DateTime(2026, 10, 1),
        targetDate: DateTime(2027, 10, 1),
        icon: '🛡️',
        colorToken: 'signalOrange',
        status: 'active',
        milestonesReached: const [],
      );

      final goalId = await goalRepo.createGoal(uid, goal);
      expect(goalId, isNotEmpty);

      // Đánh dấu mốc 25% đã chúc mừng
      await goalRepo.updateProgress(
        uid,
        goalId,
        status: 'active',
        newMilestones: const [25],
      );

      final goalDoc = await fakeFirestore
          .collection(FirestorePaths.goalsCollection(uid))
          .doc(goalId)
          .get();
      expect(goalDoc.data()?['milestonesReached'], contains(25));

      // Archive goal
      await goalRepo.setStatus(uid, goalId, 'archived');
      final archivedDoc = await fakeFirestore
          .collection(FirestorePaths.goalsCollection(uid))
          .doc(goalId)
          .get();
      expect(archivedDoc.data()?['status'], 'archived');
    });
  });
}
