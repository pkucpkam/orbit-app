import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/features/home/application/overview_providers.dart';
import 'package:quy_dao/features/home/domain/month_insight.dart';

/// Câu động lực ngắn theo tình trạng của tháng hiện tại.
class MotivationLine extends ConsumerWidget {
  const MotivationLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = switch (monthMood(ref.watch(monthOverviewProvider))) {
      MonthMood.justStarted => AppStrings.moodJustStarted,
      MonthMood.noPlan => AppStrings.moodNoPlan,
      MonthMood.comfortable => AppStrings.moodComfortable,
      MonthMood.nearLimit => AppStrings.moodNearLimit,
      MonthMood.overLimit => AppStrings.moodOverLimit,
    };
    return Text(
      message,
      textAlign: TextAlign.center,
      style: AppTextStyles.body.copyWith(color: AppTokens.slateGray),
    );
  }
}

/// Tổng kết của một tháng đã kết thúc và gợi ý cho tháng sau.
class MonthRecapCard extends ConsumerWidget {
  const MonthRecapCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(monthOverviewProvider);
    final gains = goalGains(
      ref.watch(selectedMonthTransactionsProvider),
      ref.watch(allGoalsStreamProvider).value ?? const <SavingGoal>[],
    );
    final difference = overview.balanceDifference;
    final lines = <String>[
      if (overview.hasPlan)
        difference >= 0
            ? AppStrings.recapAbovePlan(formatMoneyVnd(difference))
            : AppStrings.recapBelowPlan(formatMoneyVnd(-difference)),
      for (final gain in gains)
        AppStrings.recapGoalGain(gain.goalName, gain.percent),
      if (!overview.hasPlan)
        AppStrings.recapSuggestPlan
      else if (overview.remainingToSpend < 0)
        AppStrings.recapSuggestAdjust
      else
        AppStrings.recapSuggestKeep,
    ];
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppTokens.space8,
        children: <Widget>[
          const Text(AppStrings.monthRecap, style: AppTextStyles.itemTitle),
          for (final line in lines) Text(line, style: AppTextStyles.body),
        ],
      ),
    );
  }
}
