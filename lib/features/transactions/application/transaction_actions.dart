import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/app_preferences.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';
import 'package:quy_dao/features/transactions/domain/transaction_effect.dart';

/// Thao tác sẽ làm số tiền đã gom của mục tiêu bị âm (SAV-2).
class InsufficientGoalBalanceException implements Exception {
  const InsufficientGoalBalanceException(this.goal);

  final SavingGoal goal;
}

/// Cột mốc vừa đạt để UI hiển thị lời chúc mừng.
typedef MilestoneReached = ({SavingGoal goal, int milestone});

/// Điều phối một thao tác giao dịch: ghi batch rồi cập nhật mục tiêu. UI
/// chỉ gọi lớp này, không gọi thẳng repository.
class TransactionActions {
  TransactionActions(this._ref);

  final Ref _ref;

  /// Thêm [transaction], hoặc sửa nếu có [original].
  ///
  /// [shouldRememberChoices] tắt khi giao dịch không do người dùng tự nhập, để
  /// không đổi ví và danh mục gợi ý ở lần nhập sau.
  Future<MilestoneReached?> save(
    Transaction transaction, {
    Transaction? original,
    bool shouldRememberChoices = true,
  }) async {
    final uid = _requireUid();
    final effect = TransactionEffect.of(added: transaction, removed: original);
    final goals = _affectedGoals(effect);

    final repository = _ref.read(transactionRepositoryProvider);
    if (original == null) {
      await repository.addTransaction(uid, transaction);
    } else {
      await repository.updateTransaction(uid, original, transaction);
    }

    if (shouldRememberChoices) {
      unawaited(_rememberChoices(uid, transaction));
    }
    return _syncGoals(uid, goals, effect);
  }

  Future<void> delete(Transaction transaction) async {
    final uid = _requireUid();
    final effect = TransactionEffect.of(removed: transaction);
    final goals = _affectedGoals(effect);
    await _ref
        .read(transactionRepositoryProvider)
        .deleteTransaction(uid, transaction);
    await _syncGoals(uid, goals, effect);
  }

  /// Ghi lại giao dịch vừa xóa với đúng id cũ (nút Hoàn tác).
  Future<void> restore(Transaction transaction) async {
    final uid = _requireUid();
    final effect = TransactionEffect.of(added: transaction);
    final goals = _affectedGoals(effect);
    await _ref
        .read(transactionRepositoryProvider)
        .addTransaction(uid, transaction);
    await _syncGoals(uid, goals, effect);
  }

  String _requireUid() {
    final uid = _ref.read(currentUidProvider);
    if (uid == null) throw StateError('Chưa đăng nhập');
    return uid;
  }

  /// Các mục tiêu bị ảnh hưởng, chụp lại TRƯỚC khi ghi vì stream Firestore sẽ
  /// phản ánh batch mới ngay sau đó và khiến số tiền bị cộng hai lần.
  List<SavingGoal> _affectedGoals(TransactionEffect effect) {
    final goals =
        _ref.read(allGoalsStreamProvider).value ?? const <SavingGoal>[];
    final affected = goals
        .where((goal) => (effect.goals[goal.id] ?? 0) != 0)
        .toList();
    for (final goal in affected) {
      final delta = effect.goals[goal.id]!;
      if (delta < 0 && goal.savedAmount + delta < 0) {
        throw InsufficientGoalBalanceException(goal);
      }
    }
    return affected;
  }

  /// Cập nhật trạng thái và cột mốc của các mục tiêu sau khi ghi batch.
  Future<MilestoneReached?> _syncGoals(
    String uid,
    List<SavingGoal> goals,
    TransactionEffect effect,
  ) async {
    MilestoneReached? reached;
    for (final goal in goals) {
      final update = evaluateGoal(
        goal,
        goal.savedAmount + effect.goals[goal.id]!,
      );
      final hasNewMilestone = update.newMilestones.isNotEmpty;
      if (!hasNewMilestone && update.status == goal.status) continue;

      final isNewlyCompleted =
          update.status == GoalStatus.completed &&
          goal.status != GoalStatus.completed;
      await _ref
          .read(goalRepositoryProvider)
          .updateProgress(
            uid,
            goal.id,
            status: update.status,
            newMilestones: update.newMilestones,
            completedAt: isNewlyCompleted ? DateTime.now() : null,
          );
      if (hasNewMilestone) {
        reached = (goal: goal, milestone: update.newMilestones.last);
      }
    }
    return reached;
  }

  Future<void> _rememberChoices(String uid, Transaction transaction) async {
    final preferences = _ref.read(appPreferencesProvider);
    await preferences.setLastWalletId(uid, transaction.walletId);
    final categoryId = transaction.categoryId;
    if (categoryId != null) {
      await preferences.setLastCategoryId(uid, transaction.type, categoryId);
    }
  }
}

final transactionActionsProvider = Provider<TransactionActions>(
  TransactionActions.new,
  name: 'transactionActionsProvider',
);
