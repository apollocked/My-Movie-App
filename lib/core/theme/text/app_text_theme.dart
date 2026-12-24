import 'package:flutter/material.dart';
import 'package:my_movie/core/theme/app_colors.dart';

class AppTextTheme {
  // Bundled font (pubspec 'cairo'): no runtime download, same family the whole app already uses.
  static const _font = 'cairo';

  static final TextTheme dark = ThemeData.dark().textTheme.copyWith(
        displayLarge: TextStyle(fontFamily: _font, fontSize: 38, fontWeight: FontWeight.w800, color: AppColors.textPrimaryDark, letterSpacing: -1.0, height: 1.1),
        displayMedium: TextStyle(fontFamily: _font, fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimaryDark, letterSpacing: -0.5, height: 1.15),
        displaySmall: TextStyle(fontFamily: _font, fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.textPrimaryDark, letterSpacing: -0.4, height: 1.2),
        headlineLarge: TextStyle(fontFamily: _font, fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimaryDark, letterSpacing: -0.3, height: 1.2),
        headlineMedium: TextStyle(fontFamily: _font, fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimaryDark, letterSpacing: -0.2, height: 1.25),
        headlineSmall: TextStyle(fontFamily: _font, fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimaryDark, letterSpacing: -0.2, height: 1.3),
        titleLarge: TextStyle(fontFamily: _font, fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimaryDark, letterSpacing: -0.2, height: 1.3),
        titleMedium: TextStyle(fontFamily: _font, fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimaryDark, height: 1.4),
        titleSmall: TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimaryDark, height: 1.4),
        bodyLarge: TextStyle(fontFamily: _font, fontSize: 16, color: AppColors.textPrimaryDark, letterSpacing: 0, height: 1.5),
        bodyMedium: TextStyle(fontFamily: _font, fontSize: 15, color: AppColors.textSecondaryDark, letterSpacing: 0, height: 1.5),
        bodySmall: TextStyle(fontFamily: _font, fontSize: 14, color: AppColors.textTertiaryDark, letterSpacing: 0, height: 1.5),
        labelLarge: TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimaryDark, letterSpacing: 0.1, height: 1.4),
        labelMedium: TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textTertiaryDark, letterSpacing: 0.1, height: 1.4),
        labelSmall: TextStyle(fontFamily: _font, fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textTertiaryDark, letterSpacing: 0.1, height: 1.4),
      );

  static final TextTheme light = ThemeData.light().textTheme.copyWith(
        displayLarge: TextStyle(fontFamily: _font, fontSize: 38, fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight, letterSpacing: -1.0, height: 1.1),
        displayMedium: TextStyle(fontFamily: _font, fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight, letterSpacing: -0.5, height: 1.15),
        displaySmall: TextStyle(fontFamily: _font, fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight, letterSpacing: -0.4, height: 1.2),
        headlineLarge: TextStyle(fontFamily: _font, fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight, letterSpacing: -0.3, height: 1.2),
        headlineMedium: TextStyle(fontFamily: _font, fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight, letterSpacing: -0.2, height: 1.25),
        headlineSmall: TextStyle(fontFamily: _font, fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight, letterSpacing: -0.2, height: 1.3),
        titleLarge: TextStyle(fontFamily: _font, fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight, letterSpacing: -0.2, height: 1.3),
        titleMedium: TextStyle(fontFamily: _font, fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight, height: 1.4),
        titleSmall: TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight, height: 1.4),
        bodyLarge: TextStyle(fontFamily: _font, fontSize: 16, color: AppColors.textPrimaryLight, letterSpacing: 0, height: 1.5),
        bodyMedium: TextStyle(fontFamily: _font, fontSize: 15, color: AppColors.textSecondaryLight, letterSpacing: 0, height: 1.5),
        bodySmall: TextStyle(fontFamily: _font, fontSize: 14, color: AppColors.textTertiaryLight, letterSpacing: 0, height: 1.5),
        labelLarge: TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimaryLight, letterSpacing: 0.1, height: 1.4),
        labelMedium: TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textTertiaryLight, letterSpacing: 0.1, height: 1.4),
        labelSmall: TextStyle(fontFamily: _font, fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textTertiaryLight, letterSpacing: 0.1, height: 1.4),
      );
}
