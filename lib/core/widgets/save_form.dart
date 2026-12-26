import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';

/// Phần dùng chung của các sheet nhập liệu: khóa nút khi đang lưu, hiện lỗi tại
/// chỗ và đóng sheet khi lưu xong.
mixin SaveFormState<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _isSaving = false;
  String? _errorMessage;

  void showFormError(String message) => setState(() => _errorMessage = message);

  /// Gọi khi người dùng sửa dữ liệu, để lỗi cũ không nằm lại cạnh giá trị mới.
  /// Luôn vẽ lại form nên phần tính theo giá trị đang nhập cũng được cập nhật.
  void clearFormError() => setState(() => _errorMessage = null);

  /// Kết quả của [save] (nếu có) được trả về cho nơi đã mở sheet.
  Future<void> submitForm<R>(Future<R> Function(String uid) save) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final navigator = Navigator.of(context);
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final result = await save(uid);
      if (mounted) navigator.pop(result);
    } catch (_) {
      if (mounted) showFormError(AppStrings.errorGeneral);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// Nút Lưu kèm lỗi và các hành động phụ bên dưới.
  Widget buildSaveFooter({
    required VoidCallback onSave,
    Map<String, VoidCallback> secondaryActions = const <String, VoidCallback>{},
  }) => Column(
    children: <Widget>[
      InlineError(_errorMessage),
      PillButton(
        label: AppStrings.save,
        fullWidth: true,
        isLoading: _isSaving,
        onPressed: onSave,
      ),
      for (final MapEntry(key: label, value: action)
          in secondaryActions.entries)
        PillButton(
          label: label,
          variant: PillButtonVariant.text,
          fullWidth: true,
          onPressed: _isSaving ? null : action,
        ),
    ],
  );
}
