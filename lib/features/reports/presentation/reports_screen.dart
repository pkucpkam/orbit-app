import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/month_switcher.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/features/home/presentation/overview_cards.dart';
import 'package:quy_dao/features/reports/application/report_providers.dart';
import 'package:quy_dao/features/reports/domain/report_builder.dart';
import 'package:quy_dao/features/reports/presentation/category_donut.dart';
import 'package:quy_dao/features/reports/presentation/trend_chart.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_tile.dart';

/// Báo cáo theo tháng, quý, năm (REP-1).
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  static String _periodLabel(ReportRange range) {
    final month = monthOf(range.anchorMonthKey);
    return switch (range.period) {
      ReportPeriod.month => formatMonthLabel(range.anchorMonthKey),
      ReportPeriod.quarter => AppStrings.quarterLabel(
        (month.month - 1) ~/ 3 + 1,
        month.year,
      ),
      ReportPeriod.year => AppStrings.yearLabel(month.year),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(reportRangeProvider);
    final notifier = ref.read(reportRangeProvider.notifier);
    final report = ref.watch(reportDataProvider);
    final isCurrent = monthKeysForPeriod(
      range.period,
      range.anchorMonthKey,
    ).contains(ref.watch(currentMonthKeyProvider));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.reports)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
            child: SegmentedPills<ReportPeriod>(
              options: const <ReportPeriod, String>{
                ReportPeriod.month: AppStrings.periodMonth,
                ReportPeriod.quarter: AppStrings.periodQuarter,
                ReportPeriod.year: AppStrings.periodYear,
              },
              selected: range.period,
              onChanged: notifier.setPeriod,
            ),
          ),
          PeriodSwitcher(
            label: _periodLabel(range),
            isCurrent: isCurrent,
            onPrevious: () => notifier.shift(-1),
            onNext: () => notifier.shift(1),
            onReset: notifier.reset,
          ),
          Expanded(
            child: AsyncContent(
              values: <AsyncValue<Object?>>[report],
              skeletonHeights: const <double>[96.0, 320.0, 260.0],
              onRetry: () => ref.invalidate(monthSummariesStreamProvider),
              builder: (_) => _ReportContent(report.requireValue),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent(this.report);

  final ReportData report;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space20,
        0.0,
        AppTokens.space20,
        AppTokens.space32,
      ),
      children: <Widget>[
        if (report.isEmpty)
          const EmptyStateView(
            message: AppStrings.emptyReport,
            icon: Icons.insights_rounded,
          )
        else ...<Widget>[
          const SectionHeader(title: AppStrings.plannedVersusActual),
          SurfaceCard(
            child: Column(
              spacing: AppTokens.space12,
              children: <Widget>[
                ComparisonBars(
                  label: AppStrings.income,
                  planned: report.plannedIncome,
                  actual: report.totalIncome,
                  color: AppTokens.semanticIncome,
                ),
                ComparisonBars(
                  label: AppStrings.expense,
                  planned: report.plannedExpense,
                  actual: report.totalExpense,
                  color: AppTokens.signalOrange,
                ),
              ],
            ),
          ),
          if (report.categoryTotals.isNotEmpty) ...<Widget>[
            const SectionHeader(title: AppStrings.reportCategories),
            SurfaceCard(
              child: CategoryDonut(
                totals: report.categoryTotals,
                // Tab Giao dịch hiển thị theo tháng nên chỉ mở được chi tiết
                // khi kỳ báo cáo là một tháng.
                monthKey: report.monthKeys.length == 1
                    ? report.monthKeys.single
                    : null,
              ),
            ),
          ],
        ],
        const SectionHeader(title: AppStrings.reportIncomeVsExpense),
        SurfaceCard(child: TrendChart(months: report.trend)),
        if (report.topExpenses.isNotEmpty) ...<Widget>[
          const SectionHeader(title: AppStrings.reportTopExpenses),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (final transaction in report.topExpenses)
                  TransactionTile(transaction: transaction, showDate: true),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppTokens.space8),
        const Text(AppStrings.reportNote, style: AppTextStyles.caption),
      ],
    );
  }
}
