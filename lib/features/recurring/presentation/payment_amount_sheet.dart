import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';

/// Hỏi số tiền thực trả của khoản thay đổi theo tháng; đóng sheet với số tiền
/// đã nhập, hoặc `null` nếu người dùng bỏ qua.
class PaymentAmountSheet extends StatefulWidget {
  const PaymentAmountSheet({
    super.key,
    required this.title,
    required this.expectedAmount,
  });

  final String title;
  final int expectedAmount;

  @override
  State<PaymentAmountSheet> createState() => _PaymentAmountSheetState();
}

class _PaymentAmountSheetState extends State<PaymentAmountSheet> {
  late final TextEditingController _amountController = TextEditingController(
    text: formatGrouped(widget.expectedAmount),
  );
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _confirm() {
    final amount = parseMoney(_amountController.text);
    if (amount <= 0) {
      setState(() => _errorMessage = AppStrings.pleaseEnterAmount);
      return;
    }
    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) => AppSheet(
    title: widget.title,
    footer: Column(
      children: <Widget>[
        InlineError(_errorMessage),
        PillButton(
          label: AppStrings.confirmPaid,
          fullWidth: true,
          onPressed: _confirm,
        ),
      ],
    ),
    children: <Widget>[
      const FieldLabel(AppStrings.actualPaidAmount),
      MoneyField(
        controller: _amountController,
        onChanged: (_) => setState(() => _errorMessage = null),
      ),
      const SizedBox(height: AppTokens.space8),
    ],
  );
}
