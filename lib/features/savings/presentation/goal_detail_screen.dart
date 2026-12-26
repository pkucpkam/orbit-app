import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';
import 'package:quy_dao/features/savings/presentation/goal_pace_badge.dart';
import 'package:quy_dao/features/savings/presentation/goal_sheet.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_sheet.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_tile.dart';

class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  Future<void> _toggleArchive(
    BuildContext context,
    WidgetRef ref,
    SavingGoal goal,
  ) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(goalRepositoryProvider);
    if (goal.status != GoalStatus.archived) {
      final isConfirmed = await showConfirmDialog(
        context,
        title: AppStrings.archiveGoal,
        message: AppStrings.archiveGoalMessage,
        confirmLabel: AppStrings.archive,
      );
      if (!isConfirmed) return;
    }
    final nextStatus = switch (goal.status) {
      GoalStatus.archived when goal.savedAmount >= goal.targetAmount =>
        GoalStatus.completed,
      GoalStatus.archived => GoalStatus.active,
      _ => GoalStatus.archived,
    };
    try {
      await repository.setStatus(uid, goal.id, nextStatus);
    } catch (_) {
      showNoticeOn(messenger, AppStrings.errorGeneral);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavingGoal goal,
  ) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(goalRepositoryProvider);
    final isConfirmed = await showConfirmDialog(
      context,
      title: AppStrings.deleteGoal,
      message: AppStrings.deleteGoalMessage,
      confirmLabel: AppStrings.delete,
    );
    if (!isConfirmed) return;
    try {
      await repository.deleteGoal(uid, goal.id);
      if (context.mounted) navigator.pop();
      showNoticeOn(messenger, AppStrings.goalDeleted);
    } catch (_) {
      showNoticeOn(messenger, AppStrings.deleteGoalFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(allGoalsStreamProvider);
    final goal = goals.value?.where((goal) => goal.id == goalId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(goal?.name ?? ''),
        actions: <Widget>[
          if (goal != null) ...<Widget>[
            IconButton(
              tooltip: AppStrings.editGoal,
              onPressed: () =>
                  showAppSheet<void>(context, GoalSheet(goal: goal)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: goal.status == GoalStatus.archived
                  ? AppStrings.restore
                  : AppStrings.archiveGoal,
              onPressed: () => _toggleArchive(context, ref, goal),
              icon: Icon(
                goal.status == GoalStatus.archived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
              ),
            ),
            IconButton(
              tooltip: AppStrings.deleteGoal,
              onPressed: () => _delete(context, ref, goal),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      body: AsyncContent(
        values: <AsyncValue<Object?>>[goals],
        onRetry: () => ref.invalidate(allGoalsStreamProvider),
        builder: (context) => goal == null
            ? const EmptyStateView(message: AppStrings.goalNotFound)
            : _GoalContent(goal),
      ),
    );
  }
}

class _GoalContent extends ConsumerWidget {
  const _GoalContent(this.goal);

  final SavingGoal goal;

  void _openTransaction(BuildContext context, {required bool isWithdrawal}) =>
      showAppSheet<void>(
        context,
        TransactionSheet(
          initialType: TransactionType.saving,
          initialGoalId: goal.id,
          isWithdrawal: isWithdrawal,
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final isArchived = goal.status == GoalStatus.archived;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space20,
        AppTokens.space16,
        AppTokens.space20,
        AppTokens.space32,
      ),
      children: <Widget>[
        Center(
          child: OrbitProgressRing(
            progress: goalProgress(goal),
            arcColor: AppTokens.goalColor(goal.colorToken),
            size: 200.0,
            strokeWidth: 10.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(goal.icon, style: const TextStyle(fontSize: 36.0)),
                Text('${goalPercent(goal)}%', style: AppTextStyles.screenTitle),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        if (!isArchived) Center(child: GoalPaceBadge(goalPace(goal, today))),
        if (!isArchived && goalPace(goal, today) == GoalPace.overdue)
          const Padding(
            padding: EdgeInsets.only(top: AppTokens.space8),
            child: Text(
              AppStrings.overdueHint,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          ),
        const SizedBox(height: AppTokens.space16),
        _Milestones(goal),
        const SizedBox(height: AppTokens.space16),
        _GoalFigures(goal: goal, today: today),
        if (!isArchived) ...<Widget>[
          const SizedBox(height: AppTokens.space16),
          Row(
            spacing: AppTokens.space8,
            children: <Widget>[
              Expanded(
                child: PillButton(
                  label: AppStrings.withdraw,
                  icon: Icons.south_west_rounded,
                  variant: PillButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: goal.savedAmount <= 0
                      ? null
                      : () => _openTransaction(context, isWithdrawal: true),
                ),
              ),
              Expanded(
                child: PillButton(
                  label: AppStrings.depositMore,
                  icon: Icons.add_rounded,
                  fullWidth: true,
                  onPressed: goal.status == GoalStatus.active
                      ? () => _openTransaction(context, isWithdrawal: false)
                      : null,
                ),
              ),
            ],
          ),
        ],
        const SectionHeader(title: AppStrings.goalHistory),
        _GoalHistory(goalId: goal.id),
      ],
    );
  }
}

/// Bốn trạm 25-50-75-100% của mục tiêu.
class _Milestones extends StatelessWidget {
  const _Milestones(this.goal);

  final SavingGoal goal;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        for (final milestone in goalMilestones)
          _milestone(
            milestone,
            isReached: goal.milestonesReached.contains(milestone),
          ),
      ],
    );
  }

  static Widget _milestone(int milestone, {required bool isReached}) => Column(
    children: <Widget>[
      Icon(
        isReached ? Icons.check_circle_rounded : Icons.circle_outlined,
        color: isReached ? AppTokens.signalOrange : AppTokens.dustTaupe,
      ),
      const SizedBox(height: AppTokens.space4),
      Text('$milestone%', style: AppTextStyles.caption),
    ],
  );
}

class _GoalFigures extends StatelessWidget {
  const _GoalFigures({required this.goal, required this.today});

  final SavingGoal goal;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final remaining = math.max(0, goal.targetAmount - goal.savedAmount);
    final daysLeft = daysBetween(today, goal.targetDate);
    final deadline = formatDate(goal.targetDate);
    final figures = <String, String>{
      AppStrings.savedAmount: formatMoneyVnd(goal.savedAmount),
      AppStrings.targetAmount: formatMoneyVnd(goal.targetAmount),
      AppStrings.remaining: formatMoneyVnd(remaining),
      AppStrings.deadline: goal.status == GoalStatus.active && daysLeft >= 0
          ? '$deadline · ${AppStrings.daysLeft(daysLeft)}'
          : deadline,
      if (goal.status == GoalStatus.active)
        AppStrings.monthlySavingTarget: formatMoneyVnd(
          monthlyNeededFor(goal, today),
        ),
      if (goal.completedAt case final completedAt?)
        AppStrings.completed: formatDate(completedAt),
    };
    return SurfaceCard(
      child: Column(
        spacing: AppTokens.space12,
        children: <Widget>[
          for (final MapEntry(key: label, value: value) in figures.entries)
            Row(
              children: <Widget>[
                Text(label, style: AppTextStyles.body),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(value, style: AppTextStyles.itemTitle),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _GoalHistory extends ConsumerStatefulWidget {
  const _GoalHistory({required this.goalId});

  final String goalId;

  @override
  ConsumerState<_GoalHistory> createState() => _GoalHistoryState();
}

class _GoalHistoryState extends ConsumerState<_GoalHistory> {
  static const int _pageSize = 30;

  int _limit = _pageSize;

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(
      goalTransactionsProvider((goalId: widget.goalId, limit: _limit)),
    );
    final transactions = history.value;
    if (transactions == null) {
      return history.hasError
          ? const Text(AppStrings.errorGeneral, style: AppTextStyles.body)
          : const Center(child: CircularProgressIndicator());
    }
    if (transactions.isEmpty) {
      return const Text(AppStrings.emptyGoalHistory, style: AppTextStyles.body);
    }
    return Column(
      children: <Widget>[
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (final transaction in transactions)
                TransactionTile(transaction: transaction, showDate: true),
            ],
          ),
        ),
        if (transactions.length == _limit)
          TextButton(
            onPressed: () => setState(() => _limit += _pageSize),
            child: const Text(AppStrings.showMore),
          ),
      ],
    );
  }
}
