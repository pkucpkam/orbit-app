import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/features/recurring/application/fixed_expense_providers.dart';
import 'package:quy_dao/features/recurring/presentation/fixed_expense_tile.dart';

/// Khoản chi cố định của tháng ngay trên Tổng quan để tick nhanh.
class FixedExpensesCard extends ConsumerWidget {
  const FixedExpensesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(recurringStreamProvider).hasValue) {
      return const SizedBox.shrink();
    }
    final items = ref.watch(fixedExpenseItemsProvider);
    void openList() => context.push(AppRoutes.fixedExpenses);

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppTokens.space12),
        child: SurfaceCard(
          onTap: openList,
          child: const Row(
            children: <Widget>[
              Icon(Icons.checklist_rounded),
              SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppStrings.fixedExpenses,
                      style: AppTextStyles.itemTitle,
                    ),
                    Text(
                      AppStrings.emptyFixedExpenses,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      );
    }
    return Column(
      children: <Widget>[
        SectionHeader(
          title: AppStrings.fixedExpenses,
          actionLabel: AppStrings.manageFixedExpenses,
          onAction: openList,
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space16,
                  AppTokens.space12,
                  AppTokens.space16,
                  AppTokens.space4,
                ),
                child: FixedExpenseSummary(items),
              ),
              for (final item in items)
                FixedExpenseTile(item, key: ValueKey<String>(item.expense.id)),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space12),
      ],
    );
  }
}
