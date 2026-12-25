import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.iconName,
    this.colorToken,
    this.size = 40.0,
    this.backgroundColor,
    this.iconColor,
  });

  /// Emoji hoặc tên icon cũ.
  final String iconName;

  /// Tên màu trong [AppTokens.categoryColors] để nhuộm nhẹ nền vòng tròn.
  final String? colorToken;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;

  static IconData resolveIcon(String iconName) {
    switch (iconName) {
      case 'restaurant':
      case 'food':
        return Icons.restaurant_outlined;
      case 'home':
        return Icons.home_outlined;
      case 'directions_car':
      case 'car':
      case 'transport':
        return Icons.directions_car_outlined;
      case 'shopping_bag':
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'movie':
      case 'entertainment':
        return Icons.movie_outlined;
      case 'favorite':
      case 'health':
        return Icons.favorite_outline;
      case 'payments':
      case 'bill':
      case 'bills':
        return Icons.payments_outlined;
      case 'work':
      case 'salary':
        return Icons.work_outline;
      case 'laptop_mac':
      case 'laptop':
      case 'freelance':
        return Icons.laptop_mac;
      case 'shield':
        return Icons.shield_outlined;
      case 'flight_takeoff':
      case 'travel':
        return Icons.flight_takeoff;
      case 'savings':
        return Icons.savings_outlined;
      case 'transfer':
        return Icons.swap_horiz_rounded;
      case 'trophy':
        return Icons.emoji_events_outlined;
      case 'tag':
        return Icons.tag;
      default:
        return Icons.category_outlined;
    }
  }

  /// Tên icon cũ chỉ gồm chữ thường và gạch dưới, còn lại là emoji.
  bool get _isEmoji => !RegExp(r'^[a-z_]*$').hasMatch(iconName);

  Color get _background {
    if (backgroundColor != null) return backgroundColor!;
    if (colorToken == null) return AppTokens.liftedCream;
    return Color.alphaBlend(
      AppTokens.categoryColor(colorToken).withValues(alpha: 0.14),
      AppTokens.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: _background,
          shape: BoxShape.circle,
          border: colorToken == null
              ? Border.all(color: AppTokens.dustTaupe.withValues(alpha: 0.5))
              : null,
        ),
        alignment: Alignment.center,
        child: _isEmoji
            ? Text(
                iconName,
                textScaler: TextScaler.noScaling,
                style: TextStyle(fontSize: size * 0.48, height: 1.1),
              )
            : Icon(
                resolveIcon(iconName),
                size: size * 0.52,
                color: iconColor ?? AppTokens.inkBlack,
              ),
      ),
    );
  }
}
