import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    const textTheme = TextTheme(
      displayLarge: TextStyle(
        fontSize: 64.0,
        fontWeight: AppTokens.weightMedium,
        letterSpacing: -1.28,
        height: 1.0,
        color: AppTokens.inkBlack,
      ),
      headlineMedium: TextStyle(
        fontSize: 36.0,
        fontWeight: AppTokens.weightMedium,
        letterSpacing: -0.72,
        height: 1.22,
        color: AppTokens.inkBlack,
      ),
      titleLarge: TextStyle(
        fontSize: 24.0,
        fontWeight: AppTokens.weightMedium,
        letterSpacing: -0.48,
        height: 1.2,
        color: AppTokens.inkBlack,
      ),
      titleMedium: TextStyle(
        fontSize: 16.0,
        fontWeight: AppTokens.weightMedium,
        letterSpacing: -0.32,
        color: AppTokens.inkBlack,
      ),
      bodyLarge: TextStyle(
        fontSize: 16.0,
        fontWeight: AppTokens.weightRegular,
        height: 1.4,
        color: AppTokens.inkBlack,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.0,
        fontWeight: AppTokens.weightRegular,
        height: 1.4,
        color: AppTokens.charcoal,
      ),
      bodySmall: TextStyle(
        fontSize: 12.0,
        fontWeight: AppTokens.weightRegular,
        color: AppTokens.slateGray,
      ),
      labelLarge: TextStyle(
        fontSize: 14.0,
        fontWeight: AppTokens.weightBold,
        letterSpacing: 0.56,
        color: AppTokens.inkBlack,
      ),
      labelMedium: TextStyle(
        fontSize: 12.0,
        fontWeight: AppTokens.weightBold,
        letterSpacing: 0.48,
        color: AppTokens.slateGray,
      ),
    );

    return ThemeData(
      fontFamily: AppTokens.fontFamilyPrimary,
      fontFamilyFallback: AppTokens.fontFamilyFallbacks,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppTokens.canvasCream,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppTokens.inkBlack,
        onPrimary: AppTokens.canvasCream,
        secondary: AppTokens.signalOrange,
        onSecondary: AppTokens.white,
        tertiary: AppTokens.lightSignalOrange,
        onTertiary: AppTokens.inkBlack,
        error: AppTokens.semanticBudgetExceeded,
        onError: AppTokens.white,
        surface: AppTokens.canvasCream,
        onSurface: AppTokens.inkBlack,
        surfaceContainerHighest: AppTokens.liftedCream,
        outline: AppTokens.dustTaupe,
        outlineVariant: AppTokens.softBone,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppTokens.canvasCream,
        foregroundColor: AppTokens.inkBlack,
        elevation: AppTokens.elevationFlat,
        scrolledUnderElevation: AppTokens.elevationFlat,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: AppTokens.fontFamilyPrimary,
          fontFamilyFallback: AppTokens.fontFamilyFallbacks,
          fontSize: 18.0,
          fontWeight: AppTokens.weightMedium,
          letterSpacing: -0.36,
          color: AppTokens.inkBlack,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppTokens.liftedCream,
        elevation: AppTokens.elevationFlat,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusCard)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTokens.inkBlack,
          foregroundColor: AppTokens.canvasCream,
          elevation: AppTokens.elevationFlat,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space24,
            vertical: 14.0,
          ),
          textStyle: const TextStyle(
            fontFamily: AppTokens.fontFamilyPrimary,
            fontFamilyFallback: AppTokens.fontFamilyFallbacks,
            fontWeight: AppTokens.weightMedium,
            fontSize: 16.0,
            letterSpacing: -0.32,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppTokens.white,
          foregroundColor: AppTokens.inkBlack,
          elevation: AppTokens.elevationFlat,
          side: const BorderSide(color: AppTokens.inkBlack, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space24,
            vertical: 14.0,
          ),
          textStyle: const TextStyle(
            fontFamily: AppTokens.fontFamilyPrimary,
            fontFamilyFallback: AppTokens.fontFamilyFallbacks,
            fontWeight: AppTokens.weightMedium,
            fontSize: 16.0,
            letterSpacing: -0.32,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppTokens.inkBlack,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16,
            vertical: 8.0,
          ),
          textStyle: const TextStyle(
            fontFamily: AppTokens.fontFamilyPrimary,
            fontFamilyFallback: AppTokens.fontFamilyFallbacks,
            fontWeight: AppTokens.weightMedium,
            fontSize: 14.0,
          ),
        ),
      ),
      chipTheme: const ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppTokens.radiusButton),
          ),
        ),
        backgroundColor: AppTokens.white,
        selectedColor: AppTokens.inkBlack,
        side: BorderSide(color: AppTokens.dustTaupe, width: 1.0),
        padding: EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space8,
        ),
        labelStyle: TextStyle(
          fontFamily: AppTokens.fontFamilyPrimary,
          fontFamilyFallback: AppTokens.fontFamilyFallbacks,
          fontWeight: AppTokens.weightMedium,
          fontSize: 14.0,
          color: AppTokens.inkBlack,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: AppTokens.fontFamilyPrimary,
          fontFamilyFallback: AppTokens.fontFamilyFallbacks,
          fontWeight: AppTokens.weightMedium,
          fontSize: 14.0,
          color: AppTokens.canvasCream,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: 14.0,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: const BorderSide(color: AppTokens.dustTaupe, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: const BorderSide(color: AppTokens.dustTaupe, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: const BorderSide(color: AppTokens.inkBlack, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: const BorderSide(
            color: AppTokens.semanticBudgetExceeded,
            width: 1.5,
          ),
        ),
        hintStyle: const TextStyle(
          fontFamily: AppTokens.fontFamilyPrimary,
          fontFamilyFallback: AppTokens.fontFamilyFallbacks,
          color: AppTokens.slateGray,
          fontSize: 14.0,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTokens.inkBlack,
        actionTextColor: AppTokens.lightSignalOrange,
        contentTextStyle: const TextStyle(
          fontFamily: AppTokens.fontFamilyPrimary,
          fontFamilyFallback: AppTokens.fontFamilyFallbacks,
          fontSize: 14.0,
          color: AppTokens.canvasCream,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppTokens.liftedCream,
        elevation: AppTokens.elevationFlat,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSheet),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppTokens.signalOrange
              : AppTokens.dustTaupe,
        ),
        thumbColor: const WidgetStatePropertyAll<Color>(AppTokens.white),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppTokens.canvasCream,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radiusSheet),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppTokens.dustTaupe,
        thickness: 1.0,
        space: 1.0,
      ),
    );
  }
}
