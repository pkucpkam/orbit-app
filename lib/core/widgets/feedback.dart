import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';

const Duration _noticeDuration = Duration(seconds: 2);
const Duration _undoDuration = Duration(seconds: 5);

void showNotice(BuildContext context, String message) =>
    showNoticeOn(ScaffoldMessenger.of(context), message);

/// Dùng khi context có thể đã bị hủy (ví dụ sau khi đóng sheet).
void showNoticeOn(ScaffoldMessengerState messenger, String message) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message), duration: _noticeDuration));

/// Thông báo quan trọng, ở lại đến khi người dùng bấm đã hiểu.
void showImportantNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: true,
          action: SnackBarAction(
            label: AppStrings.understood,
            onPressed: () {},
          ),
        ),
      );

void showUndoNotice(
  ScaffoldMessengerState messenger,
  String message, {
  required VoidCallback onUndo,
}) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message),
      duration: _undoDuration,
      // SnackBar có nút hành động mặc định sẽ không tự ẩn.
      persist: false,
      action: SnackBarAction(label: AppStrings.undo, onPressed: onUndo),
    ),
  );

/// Hộp thoại xác nhận; trả về `true` khi người dùng đồng ý.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: AppTextStyles.sheetTitle),
      content: Text(message, style: AppTextStyles.body),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.cancel),
        ),
        PillButton(
          label: confirmLabel,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}

/// Thông báo lỗi đặt ngay trong biểu mẫu; ẩn khi [message] là `null`.
class InlineError extends StatelessWidget {
  const InlineError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTokens.space12),
        padding: const EdgeInsets.all(AppTokens.space12),
        decoration: BoxDecoration(
          color: AppTokens.signalOrange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
        child: Row(
          children: <Widget>[
            const Icon(
              Icons.info_outline_rounded,
              size: 18.0,
              color: AppTokens.clayBrown,
            ),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13.0,
                  color: AppTokens.clayBrown,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
