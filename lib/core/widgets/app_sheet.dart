import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';

/// Mở [sheet] từ cạnh dưới, tự nhường chỗ cho bàn phím.
Future<T?> showAppSheet<T>(BuildContext context, Widget sheet) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => sheet,
    );

/// Đóng sheet chứa [context] nếu nó còn ở trên cùng. Sau khi đăng nhập hay xóa
/// tài khoản, router có thể đã tự gỡ sheet; pop thêm lần nữa sẽ đóng nhầm trang.
void closeSheet(BuildContext context) {
  if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop();
}

/// Khung chung của các bottom sheet: thanh kéo, tiêu đề, nội dung cuộn được và
/// phần chân cố định.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
    this.footer,
  });

  final String title;
  final Widget? trailing;
  final List<Widget> children;

  /// Luôn hiển thị bên dưới phần cuộn, thường là nút Lưu.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _DragHandle(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space20,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(title, style: AppTextStyles.sheetTitle)),
                  ?trailing,
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space20,
                  AppTokens.space16,
                  AppTokens.space20,
                  AppTokens.space16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space20,
                  0.0,
                  AppTokens.space20,
                  AppTokens.space16,
                ),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36.0,
        height: 4.0,
        margin: const EdgeInsets.symmetric(vertical: AppTokens.space12),
        decoration: BoxDecoration(
          color: AppTokens.dustTaupe,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
      ),
    );
  }
}
