import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';

/// Ô số tiền cỡ lớn, tự chèn dấu phân cách hàng nghìn trong lúc nhập.
///
/// Là ô nhập thật chứ không chỉ hiển thị: có con trỏ để thấy đang nhập vào đâu
/// và nhận được bàn phím rời. Bàn phím hệ thống không bật lên vì sheet đã có
/// bàn phím số riêng.
class AmountInput extends StatelessWidget {
  const AmountInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.savedMessage,
  });

  static const double _fontSize = 38.0;

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;

  /// Thông báo khoản vừa lưu, hiện khi chưa nhập số tiền tiếp theo.
  final String? savedMessage;

  @override
  Widget build(BuildContext context) {
    final isEmpty = parseMoney(controller.text) == 0;
    final message = savedMessage;
    final style = Theme.of(context).textTheme.bodyLarge!.copyWith(
      fontSize: _fontSize,
      fontWeight: AppTokens.weightMedium,
      letterSpacing: -1.0,
      color: AppTokens.inkBlack,
    );
    final emptyStyle = style.copyWith(color: AppTokens.slateGray);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: focusNode.requestFocus,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.space12),
        child: Column(
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppTokens.space8,
                children: <Widget>[
                  IntrinsicWidth(
                    child: Semantics(
                      label: AppStrings.amount,
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        autofocus: true,
                        keyboardType: TextInputType.none,
                        // Con trỏ luôn ở cuối số nên không cần tay cầm chọn chữ.
                        enableInteractiveSelection: false,
                        inputFormatters: <MoneyInputFormatter>[
                          MoneyInputFormatter(),
                        ],
                        textAlign: TextAlign.end,
                        style: style,
                        decoration: InputDecoration(
                          hintText: '0',
                          hintStyle: emptyStyle,
                          isCollapsed: true,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                        onChanged: (_) => onChanged(),
                      ),
                    ),
                  ),
                  Text(
                    AppStrings.currencySymbol,
                    style: isEmpty ? emptyStyle : style,
                  ),
                ],
              ),
            ),
            if (isEmpty && message != null)
              Text(message, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
