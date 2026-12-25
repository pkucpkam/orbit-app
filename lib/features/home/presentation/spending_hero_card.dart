import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/features/home/application/overview_providers.dart';
import 'package:quy_dao/features/home/domain/month_overview.dart';

/// Con số quan trọng nhất của app: tháng này còn có thể chi bao nhiêu.
class SpendingHeroCard extends ConsumerWidget {
  const SpendingHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(monthOverviewProvider);
    return SurfaceCard(
      padding: const EdgeInsets.all(AppTokens.space24),
      child: overview.hasPlan ? _Remaining(overview) : const _BudgetPrompt(),
    );
  }
}

class _Remaining extends StatelessWidget {
  const _Remaining(this.overview);

  final MonthOverview overview;

  @override
  Widget build(BuildContext context) {
    final isOver = overview.remainingToSpend < 0;
    final amount = isOver ? -overview.remainingToSpend : overview.freeToSpend;
    final fixedMessage = _fixedMessage();
    return Column(
      children: <Widget>[
        OrbitProgressRing(
          progress: overview.usedPercent / 100,
          size: 196.0,
          strokeWidth: 10.0,
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  isOver ? AppStrings.overPlan : AppStrings.remainingToSpend,
                  style: AppTextStyles.label,
                ),
                const SizedBox(height: AppTokens.space4),
                FittedBox(
                  child: Text(
                    formatMoneyVnd(amount),
                    style: AppTextStyles.screenTitle.copyWith(fontSize: 30.0),
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  AppStrings.usedPercent(overview.usedPercent),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          _dailyMessage(),
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
        if (fixedMessage != null)
          Text(
            fixedMessage,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
      ],
    );
  }

  /// Giải thích vì sao con số nhỏ hơn dự tính trừ đã chi.
  String? _fixedMessage() {
    if (overview.reservedForFixed == 0) return null;
    if (overview.fixedShortfall > 0) {
      return AppStrings.fixedExpenseShortfall(
        formatMoneyVnd(overview.fixedShortfall),
      );
    }
    return AppStrings.reservedForFixed(
      formatMoneyVnd(overview.reservedForFixed),
    );
  }

  String _dailyMessage() {
    if (overview.remainingDays == 0) return AppStrings.monthEnded;
    if (overview.dailyAllowance == 0) {
      return AppStrings.daysLeft(overview.remainingDays);
    }
    return AppStrings.dailyAllowance(
      formatMoneyVnd(overview.dailyAllowance),
      overview.remainingDays,
    );
  }
}

class _BudgetPrompt extends StatelessWidget {
  const _BudgetPrompt();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const OrbitProgressRing(
          progress: 0.0,
          size: 96.0,
          child: Icon(Icons.pie_chart_outline_rounded, size: 32.0),
        ),
        const SizedBox(height: AppTokens.space16),
        const Text(
          AppStrings.budgetPrompt,
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
        const SizedBox(height: AppTokens.space16),
        PillButton(
          label: AppStrings.setBudget,
          onPressed: () => context.go(AppRoutes.budgets),
        ),
      ],
    );
  }
}
