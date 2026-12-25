import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';
import 'package:quy_dao/features/savings/presentation/goal_pace_badge.dart';
import 'package:quy_dao/features/savings/presentation/goal_sheet.dart';

/// Danh sách mục tiêu tiết kiệm (SAV-1, SAV-3).
class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(allGoalsStreamProvider);
    return Scaffold(
      body: AsyncContent(
        values: <AsyncValue<Object?>>[goals],
        onRetry: () => ref.invalidate(allGoalsStreamProvider),
        builder: (context) => _GoalList(goals.requireValue),
      ),
    );
  }
}

class _GoalList extends StatelessWidget {
  const _GoalList(this.goals);

  final List<SavingGoal> goals;

  static void _create(BuildContext context) =>
      showAppSheet<void>(context, const GoalSheet());

  @override
  Widget build(BuildContext context) {
    if (goals.isEmpty) {
      return EmptyStateView(
        message: AppStrings.emptySavings,
        icon: Icons.savings_outlined,
        actionLabel: AppStrings.newGoal,
        onAction: () => _create(context),
      );
    }
    final active = _withStatus(GoalStatus.active);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space20,
        AppTokens.space16,
        AppTokens.space20,
        AppTokens.space32,
      ),
      children: <Widget>[
        _SavingsSummary(
          goals: goals
              .where((goal) => goal.status != GoalStatus.archived)
              .toList(),
        ),
        SectionHeader(
          title: AppStrings.activeGoals,
          actionLabel: AppStrings.newGoal,
          onAction: () => _create(context),
        ),
        if (active.isEmpty)
          const Text(AppStrings.noActiveGoals, style: AppTextStyles.body),
        for (final goal in active) _GoalCard(goal),
        ..._group(AppStrings.completedGoals, GoalStatus.completed),
        ..._group(AppStrings.archivedGoals, GoalStatus.archived),
      ],
    );
  }

  List<SavingGoal> _withStatus(String status) =>
      goals.where((goal) => goal.status == status).toList();

  List<Widget> _group(String title, String status) {
    final group = _withStatus(status);
    if (group.isEmpty) return const <Widget>[];
    return <Widget>[
      SectionHeader(title: title),
      for (final goal in group) _GoalCard(goal),
    ];
  }
}

class _SavingsSummary extends ConsumerWidget {
  const _SavingsSummary({required this.goals});

  final List<SavingGoal> goals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final saved = goals.fold(0, (total, goal) => total + goal.savedAmount);
    final monthlyNeeded = goals
        .where((goal) => goal.status == GoalStatus.active)
        .fold(0, (total, goal) => total + monthlyNeededFor(goal, today));
    return SurfaceCard(
      color: AppTokens.inkBlack,
      padding: const EdgeInsets.all(AppTokens.space20),
      child: Row(
        spacing: AppTokens.space16,
        children: <Widget>[
          Expanded(child: _figure(AppStrings.totalSaved, saved)),
          Expanded(child: _figure(AppStrings.neededThisMonth, monthlyNeeded)),
        ],
      ),
    );
  }

  static Widget _figure(String label, int amount) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        label,
        style: AppTextStyles.caption.copyWith(color: AppTokens.dustTaupe),
      ),
      const SizedBox(height: AppTokens.space4),
      FittedBox(
        child: Text(
          formatMoneyVnd(amount),
          style: AppTextStyles.sheetTitle.copyWith(
            color: AppTokens.canvasCream,
          ),
        ),
      ),
    ],
  );
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard(this.goal);

  final SavingGoal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final isActive = goal.status == GoalStatus.active;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space12),
      child: SurfaceCard(
        onTap: () => context.push(AppRoutes.goalDetail(goal.id)),
        child: Row(
          children: <Widget>[
            OrbitProgressRing(
              progress: goalProgress(goal),
              arcColor: AppTokens.goalColor(goal.colorToken),
              size: 72.0,
              strokeWidth: 5.0,
              child: Text(goal.icon, style: const TextStyle(fontSize: 26.0)),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppTokens.space4,
                children: <Widget>[
                  Text(
                    goal.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.itemTitle,
                  ),
                  Text(
                    '${formatMoneyVnd(goal.savedAmount)} / '
                    '${formatMoneyVnd(goal.targetAmount)}',
                    style: AppTextStyles.caption,
                  ),
                  if (isActive)
                    Text(
                      AppStrings.monthlyNeeded(
                        formatMoneyVnd(monthlyNeededFor(goal, today)),
                      ),
                      style: AppTextStyles.caption,
                    ),
                  Wrap(
                    spacing: AppTokens.space8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      if (goal.status != GoalStatus.archived)
                        GoalPaceBadge(goalPace(goal, today)),
                      Text(
                        formatDate(goal.targetDate),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            Text('${goalPercent(goal)}%', style: AppTextStyles.itemTitle),
          ],
        ),
      ),
    );
  }
}
