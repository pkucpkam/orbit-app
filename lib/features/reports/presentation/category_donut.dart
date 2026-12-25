import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/features/reports/domain/report_builder.dart';
import 'package:quy_dao/features/transactions/application/transaction_filter_provider.dart';

/// Số lát màu tối đa. Quá sáu màu thì mắt thường khó phân biệt, nhất là với
/// người mù màu, nên phần còn lại gộp vào lát "Khác".
const int _maxSlices = 6;

typedef _Slice = ({String? categoryId, String name, int amount, Color color});

/// Biểu đồ vòng cơ cấu chi kèm danh sách đọc được không cần dựa vào màu.
class CategoryDonut extends ConsumerWidget {
  const CategoryDonut({super.key, required this.totals, this.monthKey});

  final List<CategoryTotal> totals;

  /// Có giá trị thì chạm vào danh mục sẽ mở giao dịch của tháng này.
  final String? monthKey;

  List<_Slice> _buildSlices(WidgetRef ref) {
    final categories = ref.watch(categoryMapProvider);
    final colors = AppTokens.categoryColors.values.take(_maxSlices).toList();
    final otherAmount = totals
        .skip(_maxSlices)
        .fold(0, (total, item) => total + item.amount);
    return <_Slice>[
      for (final (index, item) in totals.take(_maxSlices).indexed)
        (
          // Phần chưa phân loại không lọc được nên không cho bấm.
          categoryId: item.categoryId == uncategorizedId
              ? null
              : item.categoryId,
          name: categories[item.categoryId]?.name ?? AppStrings.uncategorized,
          amount: item.amount,
          color: colors[index],
        ),
      if (otherAmount > 0)
        (
          categoryId: null,
          name: AppStrings.other,
          amount: otherAmount,
          color: AppTokens.dustTaupe,
        ),
    ];
  }

  void _openTransactions(BuildContext context, WidgetRef ref, _Slice slice) {
    ref.read(selectedMonthKeyProvider.notifier).select(monthKey!);
    ref
        .read(transactionFilterProvider.notifier)
        .showOnlyCategory(slice.categoryId!);
    context.go(AppRoutes.transactions);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slices = _buildSlices(ref);
    final total = slices.fold(0, (sum, slice) => sum + slice.amount);
    VoidCallback? openerFor(_Slice slice) =>
        monthKey == null || slice.categoryId == null
        ? null
        : () => _openTransactions(context, ref, slice);

    return Column(
      children: <Widget>[
        SizedBox(
          height: 200.0,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              PieChart(
                PieChartData(
                  sectionsSpace: 2.0,
                  centerSpaceRadius: 66.0,
                  startDegreeOffset: -90.0,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      final index =
                          response?.touchedSection?.touchedSectionIndex ?? -1;
                      if (event is! FlTapUpEvent || index < 0) return;
                      openerFor(slices[index])?.call();
                    },
                  ),
                  sections: <PieChartSectionData>[
                    for (final slice in slices)
                      PieChartSectionData(
                        value: slice.amount.toDouble(),
                        color: slice.color,
                        radius: 26.0,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text(
                    AppStrings.totalExpense,
                    style: AppTextStyles.caption,
                  ),
                  Text(
                    formatMoneyCompact(total),
                    style: AppTextStyles.sheetTitle,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        for (final slice in slices)
          _LegendRow(
            slice: slice,
            percent: percentOf(slice.amount, total),
            onTap: openerFor(slice),
          ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.slice,
    required this.percent,
    required this.onTap,
  });

  final _Slice slice;
  final int percent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44.0),
        child: Row(
          children: <Widget>[
            Container(
              width: 12.0,
              height: 12.0,
              decoration: BoxDecoration(
                color: slice.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Text(
                slice.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body,
              ),
            ),
            Text(formatMoneyVnd(slice.amount), style: AppTextStyles.itemTitle),
            SizedBox(
              width: 44.0,
              child: Text(
                percent == 0 ? '<1%' : '$percent%',
                textAlign: TextAlign.right,
                style: AppTextStyles.caption,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
