import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/data/repositories/auth_repository.dart';
import 'package:quy_dao/features/auth/application/auth_error_message.dart';
import 'package:quy_dao/features/auth/application/session.dart';

/// Xóa tài khoản hai bước: đồng ý với hậu quả rồi xác thực lại (AUTH-3).
class DeleteAccountSheet extends ConsumerStatefulWidget {
  const DeleteAccountSheet({super.key});

  @override
  ConsumerState<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<DeleteAccountSheet> {
  final _passwordController = TextEditingController();
  late final bool _needsPassword = ref
      .read(authRepositoryProvider)
      .requiresPasswordToDelete;
  bool _hasAgreed = false;
  bool _isDeleting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final deletion = ref.read(isDeletingAccountProvider.notifier);
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });
    deletion.setDeleting(true);
    try {
      await ref
          .read(authRepositoryProvider)
          .deleteAccount(password: _passwordController.text);
      if (mounted) closeSheet(context);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = _messageFor(error));
    } finally {
      deletion.setDeleting(false);
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  static String? _messageFor(Object error) =>
      error is FirebaseException && error is! FirebaseAuthException
      ? AppStrings.needsNetwork
      : authErrorMessage(error);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDeleting,
      child: AppSheet(
        title: AppStrings.deleteAccount,
        footer: Column(
          children: <Widget>[
            InlineError(_errorMessage),
            PillButton(
              label: AppStrings.deleteAccountConfirm,
              variant: PillButtonVariant.signal,
              fullWidth: true,
              isLoading: _isDeleting,
              onPressed: _hasAgreed ? _delete : null,
            ),
          ],
        ),
        children: <Widget>[
          const Text(
            AppStrings.deleteAccountMessage,
            style: AppTextStyles.body,
          ),
          CheckboxListTile(
            value: _hasAgreed,
            onChanged: (value) => setState(() => _hasAgreed = value ?? false),
            contentPadding: EdgeInsets.zero,
            activeColor: AppTokens.inkBlack,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              AppStrings.deleteAccountAgree,
              style: AppTextStyles.body,
            ),
          ),
          if (_hasAgreed && _needsPassword) ...<Widget>[
            const FieldLabel(AppStrings.password),
            TextField(controller: _passwordController, obscureText: true),
          ],
        ],
      ),
    );
  }
}
