import 'package:flutter/foundation.dart';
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

enum _AuthStep { methods, signIn, signUp }

/// Chọn cách đăng nhập (AUTH-1). Với [isLinkingGuest], tài khoản khách được
/// nâng cấp tại chỗ và giữ nguyên dữ liệu.
class AuthSheet extends ConsumerStatefulWidget {
  const AuthSheet({super.key, this.isLinkingGuest = false});

  final bool isLinkingGuest;

  @override
  ConsumerState<AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends ConsumerState<AuthSheet> {
  static const int _minPasswordLength = 6;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  _AuthStep _step = _AuthStep.methods;
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  String? _errorMessage;

  AuthRepository get _auth => ref.read(authRepositoryProvider);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Chạy [action], hiện lỗi trong sheet hoặc đóng sheet khi thành công.
  Future<void> _run(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await action();
      if (mounted) closeSheet(context);
      if (successMessage != null) showNoticeOn(messenger, successMessage);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _submitEmail() {
    final email = _emailController.text.trim();
    // Không trim mật khẩu: khoảng trắng là ký tự hợp lệ.
    final password = _passwordController.text;
    final isSignUp = _step == _AuthStep.signUp;
    final error = switch (null) {
      _ when email.isEmpty => AppStrings.enterEmail,
      _ when password.isEmpty => AppStrings.enterPassword,
      _ when isSignUp && password.length < _minPasswordLength =>
        AppStrings.passwordMinLength,
      _ => null,
    };
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }
    _run(
      () => isSignUp
          ? _auth.createWithEmail(email: email, password: password)
          : _auth.signInWithEmail(email: email, password: password),
    );
  }

  void _resetPassword() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMessage = AppStrings.enterEmail);
      return;
    }
    _run(
      () => _auth.sendPasswordResetEmail(email),
      successMessage: AppStrings.passwordResetSent,
    );
  }

  void _goTo(_AuthStep step) => setState(() {
    _step = step;
    _errorMessage = null;
  });

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: widget.isLinkingGuest
          ? AppStrings.linkGuestTitle
          : AppStrings.loginTitle,
      children: <Widget>[
        Text(
          widget.isLinkingGuest
              ? AppStrings.linkGuestSubtitle
              : AppStrings.loginSubtitle,
          style: AppTextStyles.body,
        ),
        const SizedBox(height: AppTokens.space20),
        InlineError(_errorMessage),
        if (_step == _AuthStep.methods) ..._methods() else ..._emailForm(),
      ],
    );
  }

  List<Widget> _methods() {
    final hasApple = defaultTargetPlatform == TargetPlatform.iOS;
    return <Widget>[
      PillButton(
        label: AppStrings.signInWithGoogle,
        icon: Icons.g_mobiledata_rounded,
        fullWidth: true,
        isLoading: _isLoading,
        onPressed: () => _run(_auth.signInWithGoogle),
      ),
      const SizedBox(height: AppTokens.space12),
      if (hasApple) ...<Widget>[
        PillButton(
          label: AppStrings.signInWithApple,
          icon: Icons.apple_rounded,
          fullWidth: true,
          onPressed: _isLoading ? null : () => _run(_auth.signInWithApple),
        ),
        const SizedBox(height: AppTokens.space12),
      ],
      PillButton(
        label: AppStrings.continueWithEmail,
        icon: Icons.email_outlined,
        variant: PillButtonVariant.secondary,
        fullWidth: true,
        onPressed: _isLoading
            ? null
            : () => _goTo(
                widget.isLinkingGuest ? _AuthStep.signUp : _AuthStep.signIn,
              ),
      ),
      if (!widget.isLinkingGuest) ...<Widget>[
        const SizedBox(height: AppTokens.space12),
        PillButton(
          label: AppStrings.continueAsGuest,
          variant: PillButtonVariant.text,
          fullWidth: true,
          onPressed: _isLoading ? null : () => _run(_auth.signInAnonymously),
        ),
      ],
    ];
  }

  List<Widget> _emailForm() {
    final isSignUp = _step == _AuthStep.signUp;
    return <Widget>[
      AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const FieldLabel(AppStrings.email),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const <String>[AutofillHints.email],
              textInputAction: TextInputAction.next,
            ),
            const FieldLabel(AppStrings.password),
            TextField(
              controller: _passwordController,
              obscureText: !_isPasswordVisible,
              autofillHints: <String>[
                if (isSignUp)
                  AutofillHints.newPassword
                else
                  AutofillHints.password,
              ],
              onSubmitted: (_) => _submitEmail(),
              decoration: InputDecoration(
                suffixIcon: IconButton(
                  tooltip: AppStrings.togglePassword,
                  onPressed: () =>
                      setState(() => _isPasswordVisible = !_isPasswordVisible),
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      if (!isSignUp)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _isLoading ? null : _resetPassword,
            child: const Text(AppStrings.forgotPassword),
          ),
        ),
      const SizedBox(height: AppTokens.space16),
      PillButton(
        label: isSignUp ? AppStrings.createAccount : AppStrings.signIn,
        fullWidth: true,
        isLoading: _isLoading,
        onPressed: _submitEmail,
      ),
      const SizedBox(height: AppTokens.space8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          TextButton(
            onPressed: () => _goTo(_AuthStep.methods),
            child: const Text(AppStrings.previousStep),
          ),
          if (!widget.isLinkingGuest)
            TextButton(
              onPressed: () =>
                  _goTo(isSignUp ? _AuthStep.signIn : _AuthStep.signUp),
              child: Text(
                isSignUp ? AppStrings.haveAccount : AppStrings.createAccount,
              ),
            ),
        ],
      ),
    ];
  }
}
