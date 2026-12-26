import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/month_switcher.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';
import 'package:quy_dao/data/repositories/wallet_repository.dart';
import 'package:quy_dao/features/home/presentation/fixed_expenses_card.dart';
import 'package:quy_dao/features/home/presentation/month_message_card.dart';
import 'package:quy_dao/features/home/presentation/overview_cards.dart';
import 'package:quy_dao/features/home/presentation/spending_hero_card.dart';
import 'package:quy_dao/features/home/presentation/streak_card.dart';
import 'package:quy_dao/features/recurring/presentation/installment_tile.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_sheet.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_tile.dart';

/// Tổng quan của tháng đang xem.
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final currentMonthKey = ref.watch(currentMonthKeyProvider);
    final isCurrentMonth = monthKey == currentMonthKey;
    final summary = ref.watch(selectedMonthSummaryProvider);
    final isPastMonth = monthKey.compareTo(currentMonthKey) < 0;

    void refresh() => ref
      ..invalidate(monthSummariesStreamProvider)
      ..invalidate(allWalletsStreamProvider)
      ..invalidate(transactionsStreamProvider(monthKey));

    return Scaffold(
      body: Column(
        children: <Widget>[
          const _Header(),
          const MonthSwitcher(),
          Expanded(
            child: AsyncContent(
              values: <AsyncValue<Object?>>[
                ref.watch(monthSummariesStreamProvider),
                ref.watch(allWalletsStreamProvider),
                ref.watch(transactionsStreamProvider(monthKey)),
              ],
              skeletonHeights: const <double>[220.0, 96.0, 140.0, 88.0],
              onRetry: refresh,
              builder: (context) => RefreshIndicator(
                color: AppTokens.signalOrange,
                onRefresh: () async {
                  refresh();
                  await ref.read(monthSummariesStreamProvider.future);
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.space20,
                    AppTokens.space4,
                    AppTokens.space20,
                    AppTokens.space32,
                  ),
                  children: <Widget>[
                    if (isPastMonth) ...const <Widget>[
                      MonthRecapCard(),
                      SizedBox(height: AppTokens.space12),
                    ],
                    // Số dư ví là của hiện tại nên không áp cho tháng khác.
                    if (isCurrentMonth) ...const <Widget>[
                      SpendingHeroCard(),
                      SizedBox(height: AppTokens.space12),
                      MotivationLine(),
                      SizedBox(height: AppTokens.space12),
                    ],
                    CashFlowCard(
                      income: summary.totalIncome,
                      expense: summary.totalExpense,
                    ),
                    if (isCurrentMonth) ...<Widget>[
                      const FixedExpensesCard(),
                      const InstallmentsCard(),
                      const FeaturedGoalCard(),
                      const SizedBox(height: AppTokens.space12),
                      const StreakCard(),
                    ],
                    const _RecentTransactions(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(userProfileStreamProvider).value?.displayName ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space20,
        AppTokens.space12,
        AppTokens.space8,
        0.0,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              AppStrings.greeting(name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.screenTitle,
            ),
          ),
          IconButton(
            tooltip: AppStrings.reports,
            onPressed: () => context.push(AppRoutes.reports),
            icon: const Icon(Icons.insights_rounded),
          ),
          IconButton(
            tooltip: AppStrings.settings,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
    );
  }
}

class _RecentTransactions extends ConsumerWidget {
  const _RecentTransactions();

  static const int _limit = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(selectedMonthTransactionsProvider);
    if (transactions.isEmpty) {
      return EmptyStateView(
        message: AppStrings.emptyTransactions,
        icon: Icons.receipt_long_outlined,
        actionLabel: AppStrings.addTransaction,
        onAction: () => showAppSheet<void>(context, const TransactionSheet()),
      );
    }
    return Column(
      children: <Widget>[
        SectionHeader(
          title: AppStrings.recentTransactions,
          actionLabel: AppStrings.all,
          onAction: () => context.go(AppRoutes.transactions),
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (final transaction in transactions.take(_limit))
                TransactionTile(transaction: transaction, showDate: true),
            ],
          ),
        ),
      ],
    );
  }
}
