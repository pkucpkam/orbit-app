import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/month_switcher.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/recurring/application/fixed_expense_providers.dart';
import 'package:quy_dao/features/recurring/presentation/fixed_expense_sheet.dart';
import 'package:quy_dao/features/recurring/presentation/fixed_expense_tile.dart';

/// Danh sách khoản chi cố định của tháng đang xem.
class FixedExpensesScreen extends ConsumerWidget {
  const FixedExpensesScreen({super.key});

  static void _create(BuildContext context) =>
      showAppSheet<void>(context, const FixedExpenseSheet());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final items = ref.watch(fixedExpenseItemsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.fixedExpenses),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.addFixedExpense,
            onPressed: () => _create(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          const MonthSwitcher(),
          Expanded(
            child: AsyncContent(
              values: <AsyncValue<Object?>>[
                ref.watch(recurringStreamProvider),
                ref.watch(transactionsStreamProvider(monthKey)),
              ],
              onRetry: () => ref
                ..invalidate(recurringStreamProvider)
                ..invalidate(transactionsStreamProvider(monthKey)),
              builder: (context) => items.isEmpty
                  ? EmptyStateView(
                      message: AppStrings.emptyFixedExpenses,
                      icon: Icons.checklist_rounded,
                      actionLabel: AppStrings.addFixedExpense,
                      onAction: () => _create(context),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(AppTokens.space20),
                      children: <Widget>[
                        FixedExpenseSummary(items),
                        const SizedBox(height: AppTokens.space12),
                        SurfaceCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: <Widget>[
                              for (final item in items)
                                FixedExpenseTile(
                                  item,
                                  key: ValueKey<String>(item.expense.id),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
