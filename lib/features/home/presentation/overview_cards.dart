import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/features/home/application/overview_providers.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';
import 'package:quy_dao/features/savings/presentation/goal_pace_badge.dart';

/// Thu, chi và dư thực tế của tháng.
class CashFlowCard extends ConsumerWidget {
  const CashFlowCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(monthOverviewProvider);
    return SurfaceCard(
      child: Row(
        spacing: AppTokens.space12,
        children: <Widget>[
          _figure(
            AppStrings.income,
            overview.summary.totalIncome,
            color: AppTokens.semanticIncome,
          ),
          _figure(AppStrings.expense, overview.summary.totalExpense),
          _figure(AppStrings.balanceShort, overview.actualBalance),
        ],
      ),
    );
  }

  static Widget _figure(String label, int amount, {Color? color}) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: AppTokens.space4),
        FittedBox(
          child: Text(
            formatMoneyVnd(amount),
            style: AppTextStyles.itemTitle.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

/// So sánh dự tính với thực tế; ẩn khi tháng chưa có dự tính.
class PlannedVersusActualCard extends ConsumerWidget {
  const PlannedVersusActualCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(monthOverviewProvider);
    if (!overview.hasPlan) return const SizedBox.shrink();
    return SurfaceCard(
      onTap: () => context.go(AppRoutes.budgets),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppTokens.space12,
        children: <Widget>[
          const Text(
            AppStrings.plannedVersusActual,
            style: AppTextStyles.itemTitle,
          ),
          ComparisonBars(
            label: AppStrings.income,
            planned: overview.plannedIncome,
            actual: overview.summary.totalIncome,
            color: AppTokens.semanticIncome,
          ),
          ComparisonBars(
            label: AppStrings.expense,
            planned: overview.plannedExpense,
            actual: overview.summary.totalExpense,
            color: AppTokens.signalOrange,
          ),
          Text(
            '${AppStrings.balanceDifference}: '
            '${formatMoneyVnd(overview.balanceDifference, showPositiveSign: true)}',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

/// Hai thanh dự tính và thực tế trên cùng một tỷ lệ.
class ComparisonBars extends StatelessWidget {
  const ComparisonBars({
    super.key,
    required this.label,
    required this.planned,
    required this.actual,
    required this.color,
  });

  final String label;
  final int planned;
  final int actual;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scale = math.max(math.max(planned, actual), 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppTokens.space4,
      children: <Widget>[
        Text(label, style: AppTextStyles.label),
        _bar(AppStrings.planned, planned, scale, AppTokens.dustTaupe),
        _bar(AppStrings.actual, actual, scale, color),
      ],
    );
  }

  static Widget _bar(String label, int amount, int scale, Color color) => Row(
    children: <Widget>[
      SizedBox(width: 56.0, child: Text(label, style: AppTextStyles.caption)),
      Expanded(
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: (amount / scale).clamp(0.0, 1.0),
            child: Container(
              height: 10.0,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppTokens.radiusMicro),
              ),
            ),
          ),
        ),
      ),
      SizedBox(
        width: 68.0,
        child: Text(
          formatMoneyCompact(amount),
          textAlign: TextAlign.right,
          style: AppTextStyles.caption,
        ),
      ),
    ],
  );
}

/// Mục tiêu có hạn gần nhất trong các mục tiêu đang theo đuổi.
class FeaturedGoalCard extends ConsumerWidget {
  const FeaturedGoalCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(activeGoalsProvider);
    if (goals.isEmpty) return const SizedBox.shrink();
    final goal = goals.reduce(
      (a, b) => a.targetDate.isAfter(b.targetDate) ? b : a,
    );
    final today = ref.watch(todayProvider);
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.space12),
      child: SurfaceCard(
        onTap: () => context.push(AppRoutes.goalDetail(goal.id)),
        child: Row(
          children: <Widget>[
            OrbitProgressRing(
              progress: goalProgress(goal),
              arcColor: AppTokens.goalColor(goal.colorToken),
              size: 64.0,
              strokeWidth: 5.0,
              child: Text(goal.icon, style: const TextStyle(fontSize: 24.0)),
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
                    '${goalPercent(goal)}% · ${AppStrings.deadline} '
                    '${formatDate(goal.targetDate)}',
                    style: AppTextStyles.caption,
                  ),
                  GoalPaceBadge(goalPace(goal, today)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppTokens.slateGray),
          ],
        ),
      ),
    );
  }
}
