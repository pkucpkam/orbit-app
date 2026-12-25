import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/app_preferences.dart';
import 'package:quy_dao/core/services/notification_service.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/budget_repository.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/budgets/domain/budget_math.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';
import 'package:quy_dao/features/transactions/domain/transaction_effect.dart';

/// Thao tác sẽ làm số tiền đã gom của mục tiêu bị âm (SAV-2).
class InsufficientGoalBalanceException implements Exception {
  const InsufficientGoalBalanceException(this.goal);

  final SavingGoal goal;
}

/// Cột mốc vừa đạt để UI hiển thị lời chúc mừng.
typedef MilestoneReached = ({SavingGoal goal, int milestone});

/// Điều phối một thao tác giao dịch: ghi batch, cập nhật mục tiêu, cảnh báo
/// ngân sách. UI chỉ gọi lớp này, không gọi thẳng repository.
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
    final spentBefore = _categorySpent(transaction);

    final repository = _ref.read(transactionRepositoryProvider);
    if (original == null) {
      await repository.addTransaction(uid, transaction);
    } else {
      await repository.updateTransaction(uid, original, transaction);
    }

    if (shouldRememberChoices) {
      unawaited(_rememberChoices(uid, transaction));
    }
    unawaited(_alertBudget(uid, transaction, effect, spentBefore));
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

  int _categorySpent(Transaction transaction) =>
      _ref
          .read(monthSummariesStreamProvider)
          .value?[transaction.monthKey]
          ?.byCategory[transaction.categoryId] ??
      0;

  Future<void> _rememberChoices(String uid, Transaction transaction) async {
    final preferences = _ref.read(appPreferencesProvider);
    await preferences.setLastWalletId(uid, transaction.walletId);
    final categoryId = transaction.categoryId;
    if (categoryId != null) {
      await preferences.setLastCategoryId(uid, transaction.type, categoryId);
    }
  }

  /// Báo khi danh mục chạm 80% hoặc 100%, mỗi mức một lần mỗi tháng (BUD-4).
  Future<void> _alertBudget(
    String uid,
    Transaction transaction,
    TransactionEffect effect,
    int spentBefore,
  ) async {
    final categoryId = transaction.categoryId;
    final monthKey = transaction.monthKey;
    if (transaction.type != TransactionType.expense ||
        categoryId == null ||
        monthKey != _ref.read(currentMonthKeyProvider)) {
      return;
    }
    try {
      final budgets = await _ref
          .read(budgetRepositoryProvider)
          .watchByMonth(uid, monthKey)
          .first;
      final planned = budgets
          .where((budget) => budget.categoryId == categoryId)
          .firstOrNull
          ?.plannedAmount;
      if (planned == null) return;

      final spentAfter =
          spentBefore + effect.categoryDelta(monthKey, categoryId);
      final level = crossedBudgetLevel(
        planned: planned,
        spentBefore: spentBefore,
        spentAfter: spentAfter,
      );
      if (level == null) return;
      final isFirstTime = await _ref
          .read(appPreferencesProvider)
          .markBudgetAlertShown('${uid}_${monthKey}_${categoryId}_$level');
      if (!isFirstTime) return;
      await _ref
          .read(notificationServiceProvider)
          .showBudgetAlert(
            categoryName:
                _ref.read(categoryMapProvider)[categoryId]?.name ?? '',
            percent: level,
          );
    } catch (error, stackTrace) {
      // Cảnh báo chỉ là phần phụ, không được làm hỏng việc lưu giao dịch.
      developer.log(
        'Không gửi được cảnh báo ngân sách',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

final transactionActionsProvider = Provider<TransactionActions>(
  TransactionActions.new,
  name: 'transactionActionsProvider',
);
