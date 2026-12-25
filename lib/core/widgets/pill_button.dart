import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';

enum PillButtonVariant { primary, secondary, signal, text }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PillButtonVariant.primary,
    this.icon,
    this.fullWidth = false,
    this.isLoading = false,
  });

  static const double _height = 48.0;

  final String label;
  final VoidCallback? onPressed;
  final PillButtonVariant variant;
  final IconData? icon;
  final bool fullWidth;

  /// Khóa nút và hiện vòng quay nhỏ thay cho icon.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (variant) {
      PillButtonVariant.primary => (AppTokens.inkBlack, AppTokens.canvasCream),
      PillButtonVariant.secondary => (AppTokens.white, AppTokens.inkBlack),
      PillButtonVariant.signal => (AppTokens.signalOrange, AppTokens.white),
      PillButtonVariant.text => (Colors.transparent, AppTokens.inkBlack),
    };
    final side = variant == PillButtonVariant.secondary
        ? const BorderSide(color: AppTokens.dustTaupe, width: 1.5)
        : BorderSide.none;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: _height,
        minWidth: fullWidth ? double.infinity : 0.0,
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: variant == PillButtonVariant.text
              ? Colors.transparent
              : AppTokens.dustTaupe.withValues(alpha: 0.5),
          disabledForegroundColor: AppTokens.slateGray,
          elevation: AppTokens.elevationFlat,
          shadowColor: Colors.transparent,
          side: side,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space20,
            vertical: AppTokens.space12,
          ),
        ),
        onPressed: isLoading ? null : onPressed,
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (isLoading) ...<Widget>[
              const SizedBox.square(
                dimension: 16.0,
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  color: AppTokens.slateGray,
                ),
              ),
              const SizedBox(width: AppTokens.space8),
            ] else if (icon != null) ...<Widget>[
              Icon(icon, size: 18.0),
              const SizedBox(width: AppTokens.space8),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15.0,
                  fontWeight: AppTokens.weightMedium,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
