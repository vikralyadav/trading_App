import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

/// Palette for a dark trading terminal: a near-black slate ground so the only
/// saturated colour on screen is price movement, plus a single amber accent for
/// actions. Green/red are reserved exclusively for up/down — nothing else in
/// the app is allowed to use them.
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFF0B0E13);
  static const Color surface = Color(0xFF141922);
  static const Color surfaceRaised = Color(0xFF1B2230);
  static const Color border = Color(0xFF232C3B);
  static const Color textPrimary = Color(0xFFE6EAF2);
  static const Color textSecondary = Color(0xFF8A94A6);
  static const Color textFaint = Color(0xFF5C6577);

  static const Color up = Color(0xFF21C07A);
  static const Color down = Color(0xFFF0616D);
  static const Color accent = Color(0xFFF2B544);

  static Color forChange(bool isPositive) => isPositive ? up : down;
}

/// Number styles use tabular figures so digits never shift width as prices
/// tick. Without this, a column of live prices visibly jitters.
class AppTextStyles {
  const AppTextStyles._();

  static const List<FontFeature> tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle price = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFeatures: tabular,
    letterSpacing: -0.2,
  );

  static const TextStyle priceLarge = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w600,
    fontFeatures: tabular,
    letterSpacing: -0.6,
  );

  static const TextStyle delta = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    fontFeatures: tabular,
  );

  static const TextStyle symbol = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );

  static const TextStyle mono = TextStyle(
    fontSize: 13,
    fontFeatures: tabular,
  );
}

class AppTheme {
  const AppTheme._();

  static ThemeData dark() {
    const ColorScheme scheme = ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: Color(0xFF1A1300),
      secondary: AppColors.up,
      onSecondary: Color(0xFF00150C),
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.down,
      onError: Color(0xFF1A0004),
      outline: AppColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      dividerColor: AppColors.border,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceRaised,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.down),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.down, width: 1.4),
        ),
        hintStyle: const TextStyle(color: AppColors.textSecondary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.accent.withAlpha(38),
        surfaceTintColor: Colors.transparent,
        height: 64,
        labelTextStyle: WidgetStateProperty.all(AppTextStyles.caption),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.surfaceRaised,
        contentTextStyle: TextStyle(color: AppColors.textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.textPrimary, fontSize: 14),
        bodySmall: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
      ),
    );
  }
}
