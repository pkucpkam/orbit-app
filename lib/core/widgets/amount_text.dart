import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';

enum AmountDisplayType { neutral, income, expense }

/// Số tiền VND với chữ số đều cột; khoản thu có dấu +, khoản chi có dấu −.
class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.amount,
    this.type = AmountDisplayType.neutral,
    this.fontSize = 18.0,
    this.fontWeight = AppTokens.weightMedium,
    this.color,
  });

  final int amount;
  final AmountDisplayType type;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isIncome = type == AmountDisplayType.income;
    final isExpense = type == AmountDisplayType.expense;
    return Text(
      formatMoneyVnd(isExpense ? -amount : amount, showPositiveSign: isIncome),
      maxLines: 1,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color:
            color ?? (isIncome ? AppTokens.semanticIncome : AppTokens.inkBlack),
        letterSpacing: fontSize >= 24.0 ? -0.6 : null,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
  }
}
