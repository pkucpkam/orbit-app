import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';

/// Các kiểu chữ dùng lại trong toàn app. Phông chữ lấy từ `ThemeData`.
abstract final class AppTextStyles {
  static const TextStyle screenTitle = TextStyle(
    fontSize: 26.0,
    height: 1.2,
    fontWeight: AppTokens.weightMedium,
    letterSpacing: -0.5,
    color: AppTokens.inkBlack,
  );

  static const TextStyle sheetTitle = TextStyle(
    fontSize: 20.0,
    fontWeight: AppTokens.weightBold,
    letterSpacing: -0.4,
    color: AppTokens.inkBlack,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 17.0,
    fontWeight: AppTokens.weightMedium,
    letterSpacing: -0.3,
    color: AppTokens.inkBlack,
  );

  static const TextStyle itemTitle = TextStyle(
    fontSize: 15.0,
    fontWeight: AppTokens.weightMedium,
    color: AppTokens.inkBlack,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14.0,
    height: 1.45,
    color: AppTokens.charcoal,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13.0,
    fontWeight: AppTokens.weightMedium,
    color: AppTokens.slateGray,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12.0,
    height: 1.35,
    color: AppTokens.slateGray,
  );
}
