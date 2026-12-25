import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';

class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.onClear,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  /// Có giá trị thì hiện nút × để bỏ lựa chọn.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppTokens.canvasCream : AppTokens.inkBlack;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppTokens.inkBlack : AppTokens.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected ? AppTokens.inkBlack : AppTokens.dustTaupe,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 16.0, color: foreground),
                    const SizedBox(width: 6.0),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: AppTokens.weightMedium,
                      color: foreground,
                    ),
                  ),
                  if (onClear != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onClear,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 6.0),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18.0,
                          color: foreground,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
