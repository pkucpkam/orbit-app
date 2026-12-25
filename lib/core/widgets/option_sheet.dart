import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';

/// Một dòng trong danh sách lựa chọn.
class SheetOption<T> {
  const SheetOption({
    required this.value,
    required this.label,
    this.detail,
    this.leading,
  });

  final T value;
  final String label;
  final String? detail;
  final Widget? leading;
}

/// Mở danh sách [options] để chọn một; trả về `null` khi người dùng đóng lại.
Future<SheetOption<T>?> showOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<SheetOption<T>> options,
  required T? selected,
}) => showAppSheet<SheetOption<T>>(
  context,
  Builder(
    builder: (context) => AppSheet(
      title: title,
      children: <Widget>[
        for (final option in options)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: option.leading,
            title: Text(option.label, style: AppTextStyles.itemTitle),
            subtitle: option.detail == null
                ? null
                : Text(option.detail!, style: AppTextStyles.caption),
            trailing: option.value == selected
                ? const Icon(Icons.check_rounded, color: AppTokens.signalOrange)
                : null,
            onTap: () => Navigator.of(context).pop(option),
          ),
      ],
    ),
  ),
);
