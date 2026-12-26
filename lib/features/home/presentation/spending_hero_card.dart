import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/features/home/application/overview_providers.dart';
import 'package:quy_dao/features/home/domain/month_overview.dart';

/// Con số quan trọng nhất của app: tiền trong ví sau khi để dành khoản cố định.
class SpendingHeroCard extends ConsumerWidget {
  const SpendingHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(monthOverviewProvider);
    final hasIncome = overview.summary.totalIncome > 0;
    final fixedMessage = _fixedMessage(overview);
    return SurfaceCard(
      padding: const EdgeInsets.all(AppTokens.space24),
      child: Column(
        children: <Widget>[
          OrbitProgressRing(
            progress: hasIncome ? overview.spentPercent / 100 : 0.0,
            size: 196.0,
            strokeWidth: 10.0,
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text(
                    AppStrings.remainingToSpend,
                    style: AppTextStyles.label,
                  ),
                  const SizedBox(height: AppTokens.space4),
                  FittedBox(
                    child: Text(
                      formatMoneyVnd(overview.freeToSpend),
                      style: AppTextStyles.screenTitle.copyWith(fontSize: 30.0),
                    ),
                  ),
                  if (hasIncome) ...<Widget>[
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      AppStrings.spentOfIncome(overview.spentPercent),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Text(
            overview.dailyAllowance == 0
                ? AppStrings.daysLeft(overview.remainingDays)
                : AppStrings.dailyAllowance(
                    formatMoneyVnd(overview.dailyAllowance),
                    overview.remainingDays,
                  ),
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
      ),
    );
  }

  /// Giải thích vì sao con số nhỏ hơn tổng tiền trong ví.
  static String? _fixedMessage(MonthOverview overview) {
    if (overview.unpaidFixedExpense == 0) return null;
    return overview.fixedShortfall > 0
        ? AppStrings.fixedExpenseShortfall(
            formatMoneyVnd(overview.fixedShortfall),
          )
        : AppStrings.reservedForFixed(
            formatMoneyVnd(overview.unpaidFixedExpense),
          );
  }
}
