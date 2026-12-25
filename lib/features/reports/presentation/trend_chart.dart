import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/month_summary.dart';

const Color _incomeColor = AppTokens.semanticIncome;
const Color _expenseColor = AppTokens.signalOrange;

/// Đường thu và chi theo từng tháng; chạm để xem số chính xác.
class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.months});

  static const int _gridLines = 4;

  final List<MonthSummary> months;

  /// Bước lưới tròn (1, 2 hoặc 5 nhân lũy thừa của 10) để nhãn trục dễ đọc.
  static double niceInterval(int maxAmount) {
    if (maxAmount <= 0) return 1;
    final rawStep = maxAmount / _gridLines;
    final magnitude = math
        .pow(10, (math.log(rawStep) / math.ln10).floor())
        .toDouble();
    for (final factor in const <double>[1, 2, 5]) {
      if (factor * magnitude >= rawStep) return factor * magnitude;
    }
    return 10 * magnitude;
  }

  @override
  Widget build(BuildContext context) {
    final maxAmount = months.fold(
      0,
      (current, month) =>
          math.max(current, math.max(month.totalIncome, month.totalExpense)),
    );
    final interval = niceInterval(maxAmount);
    final maxY = interval * math.max(1, (maxAmount / interval).ceil());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Row(
          spacing: AppTokens.space16,
          children: <Widget>[
            _LegendItem(label: AppStrings.income, color: _incomeColor),
            _LegendItem(label: AppStrings.expense, color: _expenseColor),
          ],
        ),
        const SizedBox(height: AppTokens.space16),
        SizedBox(
          height: 200.0,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY,
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: AppTokens.dustTaupe.withValues(alpha: 0.5),
                  strokeWidth: 1.0,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: _buildTitles(interval),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipColor: (_) => AppTokens.inkBlack,
                  getTooltipItems: _buildTooltip,
                ),
              ),
              lineBarsData: <LineChartBarData>[
                _line((month) => month.totalIncome, _incomeColor),
                _line((month) => month.totalExpense, _expenseColor),
              ],
            ),
          ),
        ),
      ],
    );
  }

  LineChartBarData _line(int Function(MonthSummary) amountOf, Color color) =>
      LineChartBarData(
        spots: <FlSpot>[
          for (final (index, month) in months.indexed)
            FlSpot(index.toDouble(), amountOf(month).toDouble()),
        ],
        color: color,
        dotData: FlDotData(
          getDotPainter: (_, _, _, _) => FlDotCirclePainter(
            radius: 4.0,
            color: color,
            strokeWidth: 2.0,
            strokeColor: AppTokens.white,
          ),
        ),
      );

  FlTitlesData _buildTitles(double interval) => FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 46.0,
        interval: interval,
        getTitlesWidget: (value, meta) => Text(
          formatMoneyCompact(value.round()),
          style: AppTextStyles.caption,
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 26.0,
        interval: 1,
        getTitlesWidget: (value, meta) {
          final index = value.round();
          if (value != index || index < 0 || index >= months.length) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: AppTokens.space8),
            child: Text(
              AppStrings.shortMonth(monthOf(months[index].monthKey).month),
              style: AppTextStyles.caption.copyWith(fontSize: 11.0),
            ),
          );
        },
      ),
    ),
  );

  List<LineTooltipItem> _buildTooltip(List<LineBarSpot> spots) {
    const style = TextStyle(fontSize: 12.0, color: AppTokens.canvasCream);
    return <LineTooltipItem>[
      for (final (index, spot) in spots.indexed)
        LineTooltipItem(
          <String>[
            if (index == 0) formatMonthLabel(months[spot.x.round()].monthKey),
            '${spot.barIndex == 0 ? AppStrings.income : AppStrings.expense}: '
                '${formatMoneyVnd(spot.y.round())}',
          ].join('\n'),
          style,
        ),
    ];
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Container(
        width: 14.0,
        height: 3.0,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
      ),
      const SizedBox(width: 6.0),
      Text(label, style: AppTextStyles.caption),
    ],
  );
}
