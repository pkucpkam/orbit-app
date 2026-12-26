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
import 'package:quy_dao/features/savings/domain/goal_progress.dart';
import 'package:quy_dao/features/savings/presentation/goal_pace_badge.dart';

/// Thu, chi và dư thực tế của một kỳ.
class CashFlowCard extends StatelessWidget {
  const CashFlowCard({super.key, required this.income, required this.expense});

  final int income;
  final int expense;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Row(
      spacing: AppTokens.space12,
      children: <Widget>[
        _figure(AppStrings.income, income, color: AppTokens.semanticIncome),
        _figure(AppStrings.expense, expense),
        _figure(AppStrings.balanceShort, income - expense),
      ],
    ),
  );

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
