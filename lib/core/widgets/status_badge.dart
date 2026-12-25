import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';

/// Nhãn trạng thái nhỏ: icon + chữ, không dựa riêng vào màu.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space8,
        vertical: 3.0,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13.0, color: color),
          const SizedBox(width: AppTokens.space4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: AppTokens.weightMedium,
                color: AppTokens.inkBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
